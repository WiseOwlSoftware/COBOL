# PB6728: the resume unit's DECISION rows of 2026-12-04 19:50 UTC

This file stands beside the note (CLAUDE.md rule 8). `prune_worktrees.py` (dry run at origin/main 60e99a1fc6) listed 25
DECISION rows. This unit ran `--apply`, which removed the four LANDED rows (`clerk-pb6751-linage-counter-report-qualifier`,
`notes-resume-decisions-20261204g`, `-h`, `-i`). The decisions of the earlier files stand for every other row but three
new ones:

| Branch | Evidence | Decision |
|---|---|---|
| `train-20261204T071813Z` | gate run `000001-20261204T072233Z` RED (report `w20262315t1-PB6744-report.md.red`); the train lane bisected it into `-b1` and `-b2`. Each of its 22 non-merge commits ahead of origin/main is an ancestor of one of its members `worktree-wf_26b0b935-cca-1` (PB2622), `-cca-2` (PB6741), `-cca-3` (PB6744) or `worktree-wf_4367e3b9-98d-1` (PB6183), checked with `git merge-base --is-ancestor` | `train-20261204T071813Z` ABANDONED: superseded by its bisection child `train-20261204T071813Z-b2` (PB6744, gating) and by its members, whose READY reports stand at their tips, so the train lane re-trains them |
| `train-20261204T071813Z-b1` | gate run `000001-20261204T082149Z` RED (report `w20262314t4-PB6744-report.md.red`); its four non-merge commits are ancestors of `-cca-2` (PB6741) or `-cca-3` (PB6744) | `train-20261204T071813Z-b1` ABANDONED: superseded by `train-20261204T071813Z-b2` (PB6744) and by `worktree-wf_26b0b935-cca-2`, whose READY report stands at its tip |
| `worktree-wf_a205b365-ce4-1` | w20262316a (READY, Head 1804f131a1 = branch tip), PB6751; no train contains its tip | TRAIN (PB6751): its report is READY at its tip, so the train lane carries it |

**The reds are not the members'.** All three red gates of the PB6744/PB6741/PB6711 trains failed the same cases:
RepoDrift `AnalyzerBuildsOnceDriftTests.OneReleaseBuild_BuildsTheAnalyzerOnce_AndASecondNotAtAll` (13 to 19 minutes) and Unit
`ListingCliTests.ToStandardOutput_TheListingIsUtf8_AndTheDisplayLinesFollowIt` (4 to 5 minutes each). The single-member
train `train-20261204T045640Z-b2` (PB6711 alone, run `000001-20261204T063511Z`) failed the same two. `-b1` added NIST
`SQ213A` and RepoDrift `TrackedTreeScopeDriftTests.EveryPathAScopeSetsAsideByName_IsGovernedSpecificallyByItsClass` (5 m 12 s).
These are the host-load non-observation classes of kb/Work PB5970 (AnalyzerBuildsOnce, sequential NIST cases) and PB3412
(the listing CLI probe). Until PB5970 is fixed at its root, every train gate run under a full pool can red the same way,
and bisection cannot isolate a member.
