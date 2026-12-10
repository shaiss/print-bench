"""The CLI surface the workflow's policy step and the dry run consume."""

import io
import json

from growth.board import POSTED_MARKER
from growth.cli import main

CONF = """\
enabled: true
provider: zai
cadence: 0 9 * * *
max_posts_per_run: 1
require_approval: true
"""


def test_config_get(tmp_path, capsys):
    p = tmp_path / "g.conf"
    p.write_text(CONF)
    assert main(["config", "--get", "provider", "--path", str(p)]) == 0
    assert capsys.readouterr().out.strip() == "zai"


def test_config_get_unknown_key_fails(tmp_path, capsys):
    p = tmp_path / "g.conf"
    p.write_text(CONF)
    assert main(["config", "--get", "nope", "--path", str(p)]) == 1
    assert "unknown key" in capsys.readouterr().err


def test_config_get_missing_file_fails(tmp_path, capsys):
    assert main(["config", "--get", "enabled", "--path", str(tmp_path / "no.conf")]) == 1


def test_length(capsys):
    assert main(["length", "hello https://a.io"]) == 0
    assert capsys.readouterr().out.strip() == str(6 + 23)


def _daycap(monkeypatch, capsys, comments_json, args):
    monkeypatch.setattr("sys.stdin", io.StringIO(comments_json))
    rc = main(["daycap", *args])
    return rc, capsys.readouterr().out.strip()


def test_daycap_counts_and_holds_at_the_cap(monkeypatch, capsys):
    # Authors carry the gh GraphQL spelling ("github-actions", no "[bot]") — the
    # exact string the Select step feeds — while the caller trusts the REST
    # spelling. The guard must still count them, then hold at the cap.
    marker = f"{POSTED_MARKER}\nlive"
    one = json.dumps([{"body": marker, "createdAt": "2026-09-01T13:00:00Z",
                       "author": "github-actions"}])
    two = json.dumps([{"body": marker, "createdAt": "2026-09-01T13:00:00Z",
                       "author": "github-actions"},
                      {"body": marker, "createdAt": "2026-09-01T15:00:00Z",
                       "author": "github-actions"}])
    common = ["--today", "2026-09-01", "--author", "github-actions[bot]"]

    assert _daycap(monkeypatch, capsys, one, [*common, "--cap", "2"]) == (0, "clear")
    assert _daycap(monkeypatch, capsys, two, [*common, "--cap", "2"]) == (0, "hold")
    # default cap of 1: the first post already holds
    assert _daycap(monkeypatch, capsys, one, common) == (0, "hold")


def test_daycap_bad_stdin_json_fails(monkeypatch, capsys):
    monkeypatch.setattr("sys.stdin", io.StringIO("not json"))
    assert main(["daycap", "--author", "github-actions[bot]"]) == 1
    assert "bad comments JSON" in capsys.readouterr().err


def test_simulate_end_to_end(tmp_path, capsys):
    conf = tmp_path / "g.conf"
    conf.write_text(CONF)
    snap = tmp_path / "snap.json"
    snap.write_text(json.dumps([{"number": 1, "title": "Growth post: t", "labels": []}]))
    posts = tmp_path / "posts.json"
    posts.write_text(json.dumps({"1": {"text": "hi"}}))
    out_md = tmp_path / "out.md"
    out_nd = tmp_path / "out.ndjson"
    rc = main(["simulate", "--conf", str(conf), "--snapshot", str(snap),
               "--posts", str(posts), "--start", "2026-08-29T00:00:00Z",
               "--days", "2", "--out-md", str(out_md), "--out-ndjson", str(out_nd)])
    assert rc == 0
    assert "queue item #1" in out_md.read_text()
    assert '"mode": "dry-run"' in out_nd.read_text()
    assert "1 slot(s)" in capsys.readouterr().out


def test_simulate_refuses_overlong_copy(tmp_path, capsys):
    conf = tmp_path / "g.conf"
    conf.write_text(CONF)
    snap = tmp_path / "snap.json"
    snap.write_text(json.dumps([{"number": 1, "title": "t", "labels": []}]))
    posts = tmp_path / "posts.json"
    posts.write_text(json.dumps({"1": {"text": "x" * 300}}))
    rc = main(["simulate", "--conf", str(conf), "--snapshot", str(snap),
               "--posts", str(posts), "--start", "2026-08-29T00:00:00Z",
               "--days", "1", "--out-md", str(tmp_path / "o.md")])
    assert rc == 1
    assert "over the weighted" in capsys.readouterr().err


def _item(number, labels=()):
    return {"number": number, "labels": [{"name": n} for n in labels]}


def test_select_window_space_separated_capped_priority_first(tmp_path, capsys):
    # Oldest-open fifo page is #741–#800; newer priority:high items sit past it.
    # The CLI must emit a space-separated, LIMIT-capped window with those
    # priority items first — the shape the workflow Select step consumes.
    fifo = tmp_path / "fifo.json"
    fifo.write_text(json.dumps([_item(n) for n in range(741, 801)]))
    priority = tmp_path / "priority.json"
    priority.write_text(json.dumps([
        _item(1083, ["priority:high"]),
        _item(1084, ["priority:high"]),
    ]))
    assert main(["select-window", "--limit", "60",
                 "--priority-snapshot", str(priority),
                 "--fifo-snapshot", str(fifo)]) == 0
    out = capsys.readouterr().out.strip()
    nums = out.split(" ")
    assert " " in out  # space-separated, not commas/newlines
    assert len(nums) == 60
    assert nums[:2] == ["1083", "1084"]
    assert nums[2] == "741"
    assert "800" not in nums  # truncated to make room for the two priority items


def test_select_window_missing_snapshot_fails(tmp_path, capsys):
    assert main(["select-window", "--limit", "3",
                 "--fifo-snapshot", str(tmp_path / "missing.json")]) == 1
    assert "growth select-window:" in capsys.readouterr().err


def test_select_window_malformed_json_fails(tmp_path, capsys):
    bad = tmp_path / "bad.json"
    bad.write_text("not json")
    assert main(["select-window", "--limit", "3",
                 "--fifo-snapshot", str(bad)]) == 1
    assert "growth select-window:" in capsys.readouterr().err


def test_select_window_non_list_snapshot_fails(tmp_path, capsys):
    obj = tmp_path / "obj.json"
    obj.write_text(json.dumps({"number": 1}))
    assert main(["select-window", "--limit", "3",
                 "--fifo-snapshot", str(obj)]) == 1
    err = capsys.readouterr().err
    assert "growth select-window:" in err
    assert "must be a JSON list" in err
