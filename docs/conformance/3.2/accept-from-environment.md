---
cells: ["`accept-from-environment`", "`ACCEPT … FROM ENVIRONMENT name`; and `[NOT] ON EXCEPTION` on an ACCEPT or DISPLAY of an environment or command-line device", "GnuCOBOL, Micro Focus", "flagged", "none: no statement of the standard reads the environment or the command line"]
---
**The environment and the command line are read by ACCEPT and set by DISPLAY.** `ACCEPT X FROM ENVIRONMENT "HOME"` reads the environment variable a literal or an identifier names. The devices of §7 item 189 do the rest:
`DISPLAY name UPON ENVIRONMENT-NAME` names a variable, `ACCEPT X FROM ENVIRONMENT-VALUE` reads it and `DISPLAY value UPON ENVIRONMENT-VALUE` sets it for this process and the ones it starts; `ACCEPT X FROM COMMAND-LINE` reads all
arguments with one space between two, `ACCEPT N FROM ARGUMENT-NUMBER` their number, and each `ACCEPT X FROM ARGUMENT-VALUE` the next one; `DISPLAY n UPON ARGUMENT-NUMBER` makes argument *n* the next.

- **The transfer.** The receiver takes the value as a `MOVE` of an alphanumeric item of the value's own length gives it (the number of arguments, of an unsigned integer), so it is padded, truncated or converted to a number by the `MOVE` rules.
  Trailing spaces of a name or of a value the program gives are no part of it.
- **ON EXCEPTION** runs when there is no such variable or no further argument, when *n* is no argument's number, and when the name is one no variable can have (empty, or with `=`). A variable that does not exist leaves the receiver as a value of no characters does:
  spaces, or zero in a numeric item. An argument that does not exist leaves the receiver as it was. Without the phrase the statement ends and the program goes on. NOT ON EXCEPTION runs in every other case. No exception condition is raised.
- **The words.** None is reserved for this. `ENVIRONMENT` is reserved in every edition and no general format writes it after `FROM`. ON EXCEPTION belongs to the ACCEPT only where its FROM phrase names one of these; on every other device ACCEPT the phrase is refused as before.

This is GnuCOBOL's behavior, which follows Micro Focus's.
