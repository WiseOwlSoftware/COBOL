## Entry 4421 — 2026-12-05 09:11 PST — kb/Work PB6802 filed (activation tests kill a reused pid) and PB6417's third recurrence recorded

The enqueue unit of 2026-12-05 filed the one lead the train 20261205T150425Z (PB6793) review left. PB6802:
`ServerActivationTests.Dispose` kills, with its whole process tree, the pid read from `hung.pid`. On the passing path the
hang server has already ended, so the pid may name another session's process.

It also recorded a third recurrence of PB6417 beside that note. The PB6798 READY report carried no HEAD field, so the
train lane passed it over. The unit stamped the HEAD by hand after checking that the tree was clean and that the report
was newer than the tip. The addendum names a second gap: the train lane says only the foreign-account refusals, so it
passed over this one without a log line.

