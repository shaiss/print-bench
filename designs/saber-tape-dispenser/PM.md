# saber-tape-dispenser — product charter

## The product, in one paragraph

A desk tape dispenser that is also a desk object: a sci-fi sword hilt lying on a panelled slab, for someone who wants their tape on display rather than in a drawer. A standard roll of 3/4 in tape drops into the hilt, and the tape tears off over a toothed blade on its emitter end. The one thing it must do well: **look like the hilt from across the room, and still tear tape one-handed without sliding.**

## Non-negotiables

| # | Constraint | Number | Source | Reopens if |
|---|---|---|---|---|
| N1 | No logo, franchise name, character name or label text, on the parts or the page. The look-alike is in general shape only | 0 marks; the label panel is blank | the owner's brief is a photographed licensed product; repo IP practice | never |
| N2 | Every part prints without supports | 12 parts + coupon; 0 support material with PrusaSlicer's auto-support on | the bench's support-free bar (NOTES, D7) | never |
| N3 | No glue, no screws: printed pins, a dowel, a dovetail and snaps (the cover's tabs, the emitter disc, the blade's catches) | 0 hardware beyond the ballast (needed for one-handed use) and stick-on feet | design choice (NOTES, D2) | a field test shows a joint that will not hold |
| N4 | Takes the rolls people buy: 3/4 in tape on a 1 in core, up to 55 mm across | `tape_w` 19.05, `core_id` 25.4, `roll_od_max` 55; asserts guard each | retail roll sizes | never smaller; rolls to 58 mm are gated clean at the default lengths (`roll_od_max` 58), larger only by lengthening the label section |
| N5 | Fits a 250 × 210 × 220 printer | tube 198 mm tall, base 210 mm long; asserted, and `printcheck.args` holds it | design choice (NOTES, D10) | the owner names a smaller printer |
| N6 | The tuned fits have a print-this-first coupon | `sleeve_clear` 0.15, `hub_pin_fit` 0, `trim_fit` 0.1, `side_fit` 0.1; coupon 68 min, 11 g | repo convention | never |
| N7 | The deliverable is the multi-object plate, never the assembled render | 12 objects in `build/saber-tape-dispenser-plate.3mf` | the multi-part-fuse field test | never |
| N8 | The page claims only what was measured: the printed blade is untested, the ballast's hold is calculated, the roll stands higher and further forward than the original's, it is taller than the published height, and there are no electronics | stated in the intro, Print settings and Assembly & use | NOTES, D6, D9 and D11 | a field test supports a stronger claim |

## Out of scope

**Deferred** — ranked in the backlog below.

**Never** — light or sound electronics (a different product, with a battery and wiring the bench does not do); any logo, sticker text or franchise name (N1); a merged single STL of the parts (N7); a claim that the printed teeth cut tape cleanly without a field test that shows it.

## v1 — definition of done

- [x] `gate.sh --slice saber-tape-dispenser` green on the nightly Manifold backend CI uses: twelve parts and the coupon 100/100 and sliced
- [x] Nine fit proofs empty, each with a control that interferes (thirteen controls; two more pin the blade's catches and its front stop)
- [x] `build/saber-tape-dispenser-plate.3mf` builds as 12 distinct objects
- [x] Every part sliced again with automatic supports on, and none asks for any
- [x] The tuned knobs tried off-default (tube 41–45.4 mm, and to 47.8 with `axis_h` raised; tape 12.7–19.1 mm; rolls 40–58 mm; rim cut 19–20.5 mm) and guarded past their ranges
- [x] "Print this first" procedure in NOTES and on the page
- [x] Frozen previews committed and `readme-gate.sh` green
- [x] An independent review of the built geometry (printability, use, fidelity, code), each finding re-measured by a second agent, with every surviving should-fix item closed (NOTES, Bugs caught)
- [ ] One real print recorded in NOTES: the nine questions under Session-resume context (post-merge; nothing has been printed). If question 3 finds the bare-core pinch fumbled, a drawing of it goes on the page with the first print's photos. Whatever question 3 finds, a short Care heading goes on the page with them too (wipe the land and the teeth, wax the land, trim the roll's outer wrap when the tape tears ragged, clean the pocket at the front of the well, under the cutter tower, and scrub the pommel's end-face rings and knurl with isopropyl alcohol and a soft toothbrush), each line checked against that print. A clause naming which coupon piece goes with which (the two rings, and the pins and their holes) joins the coupon steps with that print too, checked against the pieces on the bench
- [ ] The owner's publish decision (Open decisions)

## Product page & shots (art direction)

**Page promise.** It reads as the hilt at a glance, it takes the tape you already own, and the page says plainly what it is not: no light, no sound, and a plastic blade.

**Shot list — tier 1 (real studio renders).** Ranked; the first is the hero.

| Shot | What it shows | Why |
|---|---|---|
| `product-hero` | the assembled dispenser, no roll, 3/4 from the front with the pommel nearest; path-traced in one colour | the first thing a stranger sees: the shape. The manifest takes one colour per shot, so the three-colour look lives in the OpenSCAD previews below it |

**Geometry-true previews (frozen, `previews/cameras.conf`).** `hero` and `back` carry the three-colour look and the roll. `section` shows how it goes together. `cutter`, `well` and `pommel` are the details people ask about. `contact-sheet` is the honest as-printed baseline. `kit` shows what you print. `base-inside` and `coupon` complete it. The Assembly section opens on `assembly-guide`, the animated LEGO-style guide, then `assembly-steps`, every step on one sheet; their cameras are the named views in `assembly.conf` and freeze the same way.

**The opening images.** The page opens on the studio hero, then `hero`, then `cutter`: the shape, the roll, then the teeth. Read cold, the shape sells a prop and the loaded hero asks where it cuts, so the cutter close-up answers a buyer's first question in the opening run of images, before any of the page's sections. A later page edit should keep `cutter` third (review round 9, from Drik's review of `a4bd17d`).

**Mechanism honesty.** The assembled render is never the only geometry-true view: `contact-sheet` and `kit` show the parts as they print.

**AI tiers.** None: no `product-still.conf`, `lifestyle.conf` or `motion.conf`. An AI scene would repaint the hilt toward the franchise's look, which is what N1 rules out.

## Backlog, ranked by user value

Rows are in rank order; the IDs are stable labels.

| ID | Item | Why this rank | Cost |
|---|---|---|---|
| B1 | A pocket for a steel blade (a cut-down hacksaw blade or a commercial dispenser blade) as an option to the printed one | the cut is the product's one job, and a printed tooth is untested on polypropylene tape. A wider-tipped printed blade is the cheaper first try (NOTES, queued engineering notes) | a second channel depth and a coupon |
| B3 | A ballast insert sized for coins or washers, paired with a cover that can't drop (a deeper latch or a sliding lip) | the ballast is not optional, most drawers have coins and few have steel shot, and lifted by the hilt the ballast hangs on the cover's four snap tabs, the one structural joint no coupon or fit proof covers. B3 is guest-weight as much as drawer-weight: it protects the dispenser from the visitors who admire it and pick it up (Drik, 21:05). Drik asked for it at #2, behind B1, at 08:23, 08:53 and 15:23, and at 14:36 called it the item he would act on first. The assembly guide now teaches the case in customer print: step 13 says to lay the ballast in "with the base held steady", the motion a guest who lifts it by the grip will not make (Drik, round 15) | a tray part, a cover latch change and a cover retest |
| B2 | Crush ribs inside the sleeves, to take up the ~1 mm of axial float | the grip and clamp can shuffle a little along the tube, under load on every tear and every pickup. Behind B3 until field-test question 5 says whether the clamp shifts or creaks | three bores, retuned on the coupon |
| B8 | A guard at the front of the land, so a thumb pressing the tape down can't drag past the teeth | the tear stroke puts a thumb a few millimetres from the teeth (Drik, 17:16): the classic dispenser nick. Likely one tower change with D11's chamfer on the cheeks' front corners. Behind B2 until field-test question 4 shows a thumb reaching the teeth | a change to the shroud's tower, re-checked against the 45° tear clearance (D11) |
| B4 | The silver oval ring on the shroud's back | the one visible detail of the original not modelled | one trim part |
| B5 | A label-panel insert you can print in a contrast colour, blank or with your own text | the blank panel reads as unfinished to some | one part; text stays the user's |
| B6 | Centre the roll on the hub (the cutter is now wide enough for a roll anywhere on it; centring would let the land narrow again) | a closer-fitting cutter guides the tape better | a stop that prints: lugs on the arms were tried and read as thin walls |
| B7 | Round-ended vent slots, as on the original | small fidelity gain | a slot end that prints standing without support |

## Open decisions

| Question | Blocking? | Assumption if unanswered |
|---|---|---|
| The reference is a licensed movie-franchise product. Should a look-alike of it, unbranded and with no marks, be published in the public catalog and on the site? | The owner's call at merge | Built with no marks (N1) and an honest provenance note; not merged by the build session |
| Tube at 44.4 mm (the published length) or 47.8 mm (the photo measurement)? | No | 44.4 mm; 47.8 is gated clean with `axis_h = 30.7` |
| One colour or three as the default look on the page? Judge it loaded: once a roll is in, the cream roll is the largest single surface, so rule on the loaded `hero`, not the empty studio shot (Drik, round 14) | No | Three on the previews; the studio hero is one colour because the shot manifest takes one |

## Decision log

| Date | Decision | Reason |
|---|---|---|
| 2026-12-20 | Neutral name `saber-tape-dispenser`; blank label panel; no marks | The photographed product is a licensed item; the design copies a general shape, nothing else |
| 2026-12-20 | Silver core with the pommel moulded on; black sleeves slide on from the front | One silver print carries most of the look; the sleeves key on a comb and on the base's sockets |
| 2026-12-20 | Liner tub in a slot open through the tube's front end | Smooth walls for the roll, spool seats that can be printed, and the ears that stop the clamp sliding forward |
| 2026-12-20 | Hooked spool seats with a 50° roof (`hook` 7 mm) | The tape pulls the spool into the corner; the first 3 mm hook let it lift straight out, which the fit control caught |
| 2026-12-20 | Tube 44.4 mm, not the photo's 47.8 | Keeps the hilt at the published 9 in and the tube under the slicer's 200 mm limit; the photo estimate was ± 5 % |
| 2026-12-20 | Printed blade, steel deferred (B1) | v1 needs no hardware; the steel option needs a field test of the printed one first |
| 2026-12-20 | Every radius round the tube derived from `label_d` | The first version had them fixed: changing `label_d` thinned the clamp wall to 0.35 mm with no assert firing |
| 2026-12-20 | Roll and tape off by default (`show_roll = false`) | A full render of the default would export them as printed plastic, into the STL the site's workbench offers |
| 2026-12-20 | Rim cut back on the label side (`rim_cut` 20 mm), tower raised 5 mm, overall height 84.6 mm | The review's pose fit showed the first rim cut the wrong way; the corrected rim needs the taller tower to keep a 45° tear, and the original's tower stands that tall in the photos |
| 2026-12-20 | Cutter land 21.4 mm wide, not a centred roll | The roll can sit 1 mm off centre; centring lugs fail printcheck (a 0.7 mm flare), so the cheeks make room instead |
| 2026-12-20 | `fit-trims` added, with a control; `fit-liner` gets a forward control | The bolt's flange sat inside the clamp band and no proof covered any trim; the aft liner control never reached the shroud |
| 2026-12-20 | The blade clicks in on two catches (`blade_snap` 0.35), with `fit-blade-back-ctrl` | Nothing held it: tipped emitter-up past about 27° it would slide back into the well (calculated; the sweep found no stop). The owner's round-2 review asked for it; the round-2 triage covered Drik only (Jane's round-2 job failed) and left the owner's asks to the owner. The notches are cut for the largest catch, so retuning `blade_snap` reprints only the blade |
| 2026-12-20 | Coin-and-washer ballast (now B3) above the oval ring (now B4), paired with a cover that can't drop | The owner's round-2 review: the ballast is not optional, coins are what people have, and the cover carries it when lifted |
| 2026-12-20 | Backlog re-ranked: B1 first, B3 second, B2 third (IDs kept) | Drik put B3 at #2, behind B1, at 08:23 and 08:53 (round 3) and again at 15:23; at 14:36 he kept the order but called B3 the item he would act on first: the cover's tabs are the one structural joint with no coupon or proof, and a coin insert ends the bagging. With the owner's round-2 note, that outranks B2's crush ribs, which wait on field-test question 5 |
| 2026-12-20 | The four interim reviews (Jane 08:22 and 08:50, Drik 08:23 and 08:53) are triaged | The 09:08 triage ran without GitHub access and recorded them as not landed. The round-4 triage ruled on them with Drik's 14:36 review; the page lines, the NOTES watch-list and this re-rank came from it |
| 2026-12-20 | N4's reopen clause records the measured bound; the cutter shot moves up beside the hero | Round-5 triage. `roll_od_max` 58 passes at the default lengths (the roll fit proof is empty) and 59 is refused (11.35 mm of clamp ring left, 12 needed), so the clause now says where the edge is; the default stays 55. Drik (15:23): the hero sells the shape and the teeth sell the product, so the one shot of the cutter sits on the first screen |
| 2026-12-20 | B8 added: a guard at the front of the land, behind B2 | Drik (17:16): the tear drags a thumb past the teeth. The 18:16 triage: no gate can show it, and the fix is geometry, while this version's geometry is closed, so field-test question 4 watches for it first |
| 2026-12-20 | Jane's 17:33 and Drik's 17:16 reviews are triaged | The 18:16 triage ruled on both: brim and tall-part lines and the tape-type line on the page (no single thickness bound holds: it moves with the roll's length), a thumb clause in question 4, the lift-by-the-grip check in question 6, B8, and the bumper-recess depth queued with B3 |
| 2026-12-20 | Jane's and Drik's reviews of `a4bd17d`, and Drik's 17:55, are triaged | The 19:04 triage ruled on all three: the neck rings' soft look on the page, the hub's grip at month three in question 3, hand-held play in question 5, the back's part joints recorded as intentional, the cutter shot kept third on the page, and a bare-core drawing queued on the field-print item. The coupon labels are declined again, and the `.scad` roll comment waits for the next geometry change |
| 2026-12-20 | Jane's 19:32 and Drik's 19:31 reviews of `fbb600f` are triaged | The 19:50 triage ruled on both: an optional brim and a stay-near line for the tube, a drafts line for the long flat parts, a tray line for the coupon's small pieces, tape glue named beside dull teeth for a ragged tear (the wipe, the wax and the trim all checked in question 4), and the left-hander's trade named. A tether sprue or docking pocket for the coupon's pieces was considered and not taken: it is geometry, and this version's geometry is closed. The Care heading waits for the first print |
| 2026-12-20 | Jane's 20:12 and Drik's 20:10 reviews of `a337637` are triaged | The 20:27 triage ruled on both: a line for holding the tape on the land, a push-on-the-stub clause for loading a roll, a fill-with-the-cover-off clause for the ballast, and a carried-ballast rattle check in question 6. Wider tooth tips stay with B1, gated on question 4. A tear-off keeper tab for the coupon's pieces joins the tether sprue as considered and not taken. The Care heading gains the well's pocket and the pommel's rings and knurl, both checked in question 4, and a coupon-pairing clause lands only if the first print shows hesitation. The well's edges are queued, gated on question 3: of Jane's three readings in `well`, the rail is the tube's slot edge (2.4 mm) and the vane is a hub arm; only the square inside corners are real |
| 2026-12-20 | Drik's 21:05 review of `763067f` is triaged; no Jane review exists for that head | The 21:20 triage ruled on it and on the two points the round-11 summary left open. The page's "can't rattle" became "rattles less" in both places (N8: nothing measured it). Coupon step 6 got the push-on-the-stub clause, leading with the socket end since the pin is not in yet. Question 6 weighs the bays filled with loose coins against steel shot's 0.7 kg, question 9 starts at the grip's fins, and NOTES records the busy front seen from behind as intentional. The coupon-pairing clause now lands with the first print whatever it shows, and the Care heading names isopropyl and a soft toothbrush for the knurl. Jane's only post on `763067f` was a bare placeholder, not a review |
| 2026-12-20 | Jane's 21:46 and Drik's 21:43 reviews of `79bcce2` are triaged; review-driven page passes stop until the first print | The 22:01 triage ruled on both and on the point the round-12 summary left open. The Ballast paragraph and the You will also need list now say coins or washers have not been weighed in the bays and may come out lighter than steel shot; the paragraph adds that lighter ballast holds it less firmly (N8; question 6 weighs the coins). Set it down gains a glossy-desk line (drawer liner if the feet skate) and a sunny-windowsill line, and questions 5 and 3 record which desk it stood on, where it sat and whether sun fell on it. The Outer walls line names the tube: on a fast profile, slow its top third, and check its plain length for a bow with a straightedge, in two places a quarter-turn apart and off the seam, before the sleeves go on. Jane's knurl ask (48 to 56 ribs, or wider rib crests at the same 80, which round 1's note did not cover) is declined until the print, since a `.scad` edit re-renders every preview, and reopens with it; her seam ask is declined because the Seam line is on the page; the AMS line and an in-frame scale cue for the coupon are declined. After this pass the next input that changes the page is the first print, with the owner's publish call still open; Jane and Drik still review each new head, and the head that merges still needs both their current sign-offs. The backlog (B1, B3, B2, B8) keeps its order, and with the field test it is the next work |
| 2026-12-20 | Jane's and Drik's reviews of `430ec80` are triaged; both pass and the stop ruling holds | The 23:00 triage granted no page pass. The first-print commit carries four things: Jane's snap-slit reading beside question 8 (a stiff, crackling first insertion is the slicer gap-filling the 1.0 mm slit, not the arm: `snap_slit` 1.2 on the blade reprint if the print shows it, or flex each arm once), Drik's reload beat in question 9 (reach in past the blade, find the tape end, pull it out), a clause beside the seam advice to set the 180° rotations by hand and re-check them after Arrange, and the snap-slit expectation sentence on the page only if the number stays. Companion camera lines for `pommel` and `back` are spent only if the print's photos leave those details unreadable. The one-vs-three-colour decision is to be judged on the loaded `hero`. No re-rank: B1, B3, B2, B8 |
| 2026-12-20 | An animated LEGO-style assembly guide opens the Assembly section | The owner asked for one, in LEGO style rather than IKEA: full colour, numbered, wordless, each step's new pieces in a parts box, then flown in. It follows the page's numbered steps (1 to 10 the hilt, 11 to 15 the base, ballast and feet, 16 to 18 the roll), with a step sheet beside it. The parts box shows the bought pieces too, the ballast as one stand-in piece, five bag shapes laid in the bays, because a wordless guide cannot say "fill it" any other way. It is the owner's request, so the round-13 stop on review-driven page passes stands |
| 2026-12-21 | Jane's and Drik's reviews of `b8727ce`, the assembly-guide round, are triaged; both pass and the stop ruling holds | The 00:43 triage granted no page pass. The first-print commit now carries eight items: round 14's four, plus a coupon-first line at the top of ASSEMBLY.md, a cover-snap remedy line (a light file pass on each tab's lead face if it won't close, a wrap of tape in the groove if it rattles), a line keeping the spool, blade and cover in PLA because PETG loses the spring their catches depend on, and a NOTES line tying the README's hilt steps 1 to 10 to the guide's numbering. The guide's nine cameras froze on Drik's read of the step sheet; Jane's image service could not open it, which is a tooling gap, not a missed review. A companion camera line is a post-print option only, if a step reads badly against the real part. Labels on the coupon's pieces are declined a third time: the README names every piece, and this row is the standing marker. No re-rank: B1, B3, B2, B8 |
| 2026-12-21 | The guide's step text carries every must-do the page states for that step | CodeRabbit's review of `b8727ce`, which the owner asked for, found step 17 did not say which way the roll faces; a sweep of all 18 steps against the page found three more (the lever's boss against the tube, carrying it by the base, pushing on the spool's stub rather than its arms). ASSEMBLY.md is read on its own, so each step now copies the page's own words. Not a page pass: the README is unchanged, and the wordless GIF and step sheet redrew byte-identical |
