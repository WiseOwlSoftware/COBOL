      *>--- conformance-case
      *> id: value-second-literal-nonnumeric
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-GR-VI.5.15.4-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the source text shows it"}
      *> control: value-later-literals-comply-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.4 GR1a: "If the category of the item is numeric,
      *> all literals in the VALUE clause must be numeric." The later
      *> editions keep it (§2002:13.16.61.2 SR2, §2014:13.18.63.2 SR2,
      *> §2023:13.18.63.3 SR2).
      *> The first literal is numeric, the second is not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VJ2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC 99 VALUE 12.
           88  C1 VALUE 5 12.
       01  N2 PIC 99 VALUE 6.
<<         88  C2 VALUE 5 "A".
       01  X3 PIC X(3) VALUE "5".
           88  C3 VALUE "A" "5".
       01  N4 PIC 9 VALUE 8.
           88  C4 VALUE 1 THRU 3 7 THRU 9.
       01  G5 VALUE "ABCD".
           05  H5.
               10  I5 PIC XX.
               10  J5 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C1 DISPLAY "C1".
           IF C2 DISPLAY "C2".
           IF C3 DISPLAY "C3".
           IF C4 DISPLAY "C4".
           DISPLAY I5 "/" J5.
           STOP RUN.
