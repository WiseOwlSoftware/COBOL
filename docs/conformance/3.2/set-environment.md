---
cells: ["`set-environment`", "`SET ENVIRONMENT name TO value`", "Micro Focus and GnuCOBOL", "flagged", "none: the standard has no access to the environment"]
---
**The statement sets an environment variable for this process and the ones it starts.** The name and the value are literals or items; spaces at their ends are no part of them. It does what
`DISPLAY name UPON ENVIRONMENT-NAME` and `DISPLAY value UPON ENVIRONMENT-VALUE` do together (accept-from-environment), and `ACCEPT X FROM ENVIRONMENT name` reads the variable. A name no variable can have
(empty, or with `=`) sets nothing and the program goes on.

GnuCOBOL's own settings, the variables that begin with `COB_`, mean nothing to Wise Owl COBOL. A program that sets one compiles and runs, and the setting has no effect. The `WISEOWL_COBOL_*` variables that choose a terminal or a file's
directory are read when the run unit first needs them.
