## Entry 4287 — 2026-12-02 14:03 PST — PB3887 retired: GnuCOBOL fixed A ** B ** C in r5758

GnuCOBOL's grammar evaluated chained exponentiation right to left, so `2 ** 3 ** 2` gave 512 instead of 64 (§2023:8.8.1.2 GR3). We reported it on the bug-gnucobol mailing list on 2026-10-29. Checked against GnuCOBOL's Subversion repository on 2026-12-02: the fix is r5758 on the 3.x branch (2026-10-30, Sergey Kashyrin, `parser.y (exp_factor)` made left-recursive) and r5778 on trunk (2026-11-13). PB3887 is now `retired` and `fixed-upstream`, and its `upstream_ref` names the commit. Addendum: kb/Work/PB3887/2026-12-02-fixed-upstream-r5758.md.

