**2026-12-02: confirmed fixed upstream in r5758 (3.x branch) and r5778 (trunk).**

The maintainer said on the bug-gnucobol thread that he pushed the fix on 2026-10-30. This addendum checks that against GnuCOBOL's Subversion repository instead of the thread. Each item was read on 2026-12-02 from https://svn.code.sf.net/p/gnucobol/code/ at HEAD r5791:

- `svn log` of `branches/gnucobol-3.x/cobc/parser.y` (read with a WebDAV log-report): r5758, 2026-10-30, ska00, "fix ordering for A ** B ** C (parser-change)  tests by sf-mensch".
- `svn log` of `trunk/cobc/parser.y`: r5778, 2026-11-13, ddeclerck, "Merged revisions 5758, 5759, 5761, 5768, 5769, 5771 from branches/gnucobol-3.x".
- `cobc/ChangeLog` on both lines: "2026-10-30  Sergey Kashyrin: * parser.y (exp_factor): fix ordering for A ** B ** C".
- `cobc/parser.y` at HEAD on both lines reads `exp_factor: exp_factor EXPONENTIATION exp_unary`. That rule is left-recursive, so `**` is left-associative. It is the change this note's verification table tested on r5751, where `A ** B ** C` gave 64 as §2023:8.8.1.2 GR3 requires.

The upstream test that the commit message credits to sf-mensch was not read, and the repro was not re-run on a post-r5758 build. The evidence above is the commit, the ChangeLog entry and the rule as it now stands in the source.

The note's frontmatter is now `status: retired` and `upstream_status: fixed-upstream`, as in kb/Work PB3899, PB4500 and PB4538. `upstream_ref` now names the commit, https://sourceforge.net/p/gnucobol/code/5758/. The mailing-list thread it named before stays linked in the note body.
