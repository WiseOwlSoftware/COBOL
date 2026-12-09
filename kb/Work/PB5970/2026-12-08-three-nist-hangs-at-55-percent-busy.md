# PB5970 addendum (2026-12-08, account 1): SQ217A, IC114A and SQ204A hung with the host only 53-56 % busy

The PB6912 step-3 gate (`wf_d5f6ae0f-e57-1`, run `000001-20261208T122218Z`, head 1abbe846ff) went RED on three
HarnessNonObservations of the NIST differential, each TimedOut twice at 120000 ms:

| case | attempt 1 | attempt 2 |
|---|---|---|
| SQ217A | 1.0 s CPU, host 56 % busy | 1.4 s CPU, host 54 % busy |
| IC114A | 1.0 s CPU, host 56 % busy | 1.9 s CPU, host 53 % busy |
| SQ204A | 1.1 s CPU, host 54 % busy | 1.5 s CPU, host 54 % busy |

One other gate ran beside it (PB6913's). This note's title explains the timeouts as a host at 98-100 % CPU. Here
about half of 32 processors sat idle, and each program used one or two seconds of processor time in 120. So
starvation for CPU does not explain these. The programs wait on something, as the AnalyzerBuildsOnce build did in
the same hour (`kb/Work/PB6641/2026-12-08-hang-at-55-percent-busy.md` on branch pb6913-semgrep-biginteger-comments). The
root-cause work should look at what a NIST program waits on: a file, a lock or a child process.
