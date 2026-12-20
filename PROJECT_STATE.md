# Project State: talk-agent-runtime-goat

Phase: 2.3 Verify
Approved: 2026-12-20T00:12:52Z by Michael (sha256:2e451c940530)

## Lifecycle
- [x] 1.1 Research
- [x] 1.2 Plan
- [x] 1.3 Approve
- [x] 2.1 Test
- [x] 2.2 Implement
- [x] 2.3 Verify  ← you are here (#19 only)
- [ ] 3.1 Stage
- [ ] 3.2 Confirm CI
- [ ] 3.3 Promote

## Contracts
- PRD 16, `prds/16-securitycon-lightning-talk.md`. Approved-by: Michael@2026-12-20T00:12:52Z, sha256:2e451c940530 of the
  whole file

## Current Plan
`prds/16-securitycon-lightning-talk.md` (issue #16), approved 2026-12-20. It delivers the accepted 10-minute lightning talk at Open Source
SecurityCon, Barcelona, Monday 2027-03-15, 17:45 to 17:55, room D2 (Sessionize 1366407).

The 30-minute main session (Sessionize 1358632) was declined on 2026-12-07.

- [ ] #17 Versions, compatibility and CNCF status done 2026-12-20. Open: escape catalog, new
  runtime CVEs, the two overlapping talks
- [ ] #18 Threat model and scoring
- [x] #19 Harness on runc, gVisor and Kata
- [ ] #20 Escapes on each runtime alone (after #18, #19)
- [ ] #21 Policy layer and rerun (after #20)
- [ ] #22 License and lab quickstart done; clean-machine rerun open (after #21)
- [ ] #23 Deck, recorded backup, PDF by 2027-03-10 (after #21)
- [x] #5 Declare the E2E command

## Branch & Tests
- Branch: staging
- Working tree: clean after the acceptance commit
- Last CI: none configured

## Phase History
- 2026-10-10T23:08:00Z 1.1 · repo initialized, research imported
- 2026-10-10T23:08:00Z 1.1 → 1.2 research complete, planning the abstract
- 2026-10-11T00:30:00Z 1.2 · research revalidated, abstract draft v1 written
- 2026-10-11T16:00:43Z 1.2 · reframed as runtime bake-off, retitled, abstract at draft v6
- 2026-10-14T21:15:19Z 1.2 · abstract confirmed submitted; awaiting notification
- 2026-10-16 1.2 · identity check (issue #1): README and AGENTS.md point at talks-knowledge and conference-knowledge; CLAUDE.md symlink still to add
- 2026-10-16 1.2 · heavy gate (issue #3): no E2E tests exist yet, so AGENTS.md states there is no E2E command until the demo harness lands
- 2026-10-16 1.2 · CLAUDE.md symlink (issue #4): CLAUDE.md links to AGENTS.md, checked by IdentityTest
- 2026-10-16 1.2 · E2E line (issue #5): no harness yet, so the `No E2E command yet:` line stays; the dispatcher's E2E sweep files once per repo and will not re-file #3
- 2026-10-16 1.2 · closing #1 (issue #6, question 70): Michael closes #1 by hand with a comment naming 96e7985 and 6750229; no wait for main
- 2026-10-16 1.2 · #5 waits (question 66): after the CFP notification, file 'Build the demo harness' and mark #5 blocked on it
- 2026-10-16 1.2 · #5 hold (question 78): Michael applies agent-stop on #5 until the notification; the blocked-by link to the harness issue then replaces it
- 2026-10-16 1.2 · #1 ladder (issue #7, question 65): settled by question 70; #1 is kept, not re-dispatched, and closed by Michael by hand
- 2026-10-16 1.2 · attribution (issue #9): question 32 was decided by the coordinator under Michael's standing rules, not by Michael; correction appended to decisions.md
- 2026-10-16 1.2 · attribution (issue #10): questions 66, 70 and 78 were decided by hecaton's research under Michael's standing rules, not by Michael; correction appended to decisions.md
- 2026-10-17 1.2 · lightning cut (issue #11): `abstract/securitycon-eu-2027-lightning.md` tracks the Open Source SecurityCon submission; abstract stays in talks-knowledge; not submitted as of 2026-10-17, awaiting Michael
- 2026-10-19 1.2 · lightning cut submitted (issue #11, question 178): Sessionize confirmation of 2026-10-18 16:27 UTC found; title and description as submitted recorded in `abstract/securitycon-eu-2027-lightning.md`
- 2026-11-23 1.2 · gVisor's CNCF status (issue #13): gVisor is CNCF Sandbox since 2026-09-28; submitted Sessionize text stands with dated corrections in `abstract/`, research notes annotated, verification record corrected, deck and scoreboard to say CNCF Sandbox
- 2026-12-08 1.2 · main session declined (issue #12): KubeCon + CloudNativeCon Europe 2027 declined session 1358632 on 2026-12-07 (Sessionize session page; no notification mail had arrived by 2026-12-08 00:27 UTC); the keep-or-withdraw decision does not arise; the lightning cut (1366407) stands on its own, in evaluation until 2026-12-14
- 2026-12-19 1.2 · lightning talk accepted; PRD 16 drafted and issues #16 to #23 filed
- 2026-12-20 1.2 → 1.3 · PRD 16 approved with the four recommended answers
- 2026-12-20 2.1 → 2.3 · #19: lab harness passes its end-to-end test on Tanjiro, 12 of 12 checks
