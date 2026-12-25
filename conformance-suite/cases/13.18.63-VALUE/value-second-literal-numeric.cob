      *>--- conformance-case
      *> id: value-second-literal-numeric
      *> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4, 1985-GR-VI.5.15.4-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the source text shows it"}
      *> control: value-later-literals-comply-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.4 GR1b: "all literals in the VALUE clause must
      *> be nonnumeric literals" for an alphanumeric item. The later
      *> editions keep it (§2002:13.16.61.2 SR4, §2014:13.18.63.2 SR4,
      *> §2023:13.18.63.3 SR4).
      *> The first literal is nonnumeric, the second is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VJ3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC 99 VALUE 12.
           88  C1 VALUE 5 12.
       01  N2 PIC 99 VALUE 6.
           88  C2 VALUE 5 6.
       01  X3 PIC X(3) VALUE "5".
<<         88  C3 VALUE "A" 5.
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
