      *>--- conformance-case
      *> id: c13n2-value-dynamic-no-to-same-entry
      *> rules: [SR-13.18.63.3-22, 2014-SR-13.18.63.2-19]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13n2-value-dynamic-no-to-same-entry-ok
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR22: "A VALUE clause without the TO phrase shall
      *> not be specified in the same entry as an OCCURS clause with a
      *> DYNAMIC phrase but no TO phrase, or in any entry subordinate to
      *> such an OCCURS clause." (§2014:13.18.63.2 SR19 says the same.)
      *> This leg: the VALUE clause and the OCCURS DYNAMIC clause without
      *> TO are in one entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2993C4EC7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
<<        05 T PIC X OCCURS DYNAMIC VALUE "a" FROM (1).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY T(1)
           STOP RUN.
