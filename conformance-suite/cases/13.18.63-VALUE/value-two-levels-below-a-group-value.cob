      *>--- conformance-case
      *> id: value-two-levels-below-a-group-value
      *> rules: [SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11, 1985-GR-VI.5.15.6-3]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the source text shows it"}
      *> control: value-later-literals-comply-ok
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR3: "The VALUE clause cannot be stated at the
      *> subordinate levels within this group." The later editions keep
      *> it (§2002:13.16.61.2 SR11, §2014:13.18.63.2 SR12,
      *> §2023:13.18.63.3 SR13).
      *> I5 is two levels below G5, and H5 between them has no VALUE
      *> clause. A compiler that looks at the items directly below the
      *> group only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VJ5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N1 PIC 99 VALUE 12.
           88  C1 VALUE 5 12.
       01  N2 PIC 99 VALUE 6.
           88  C2 VALUE 5 6.
       01  X3 PIC X(3) VALUE "5".
           88  C3 VALUE "A" "5".
       01  N4 PIC 9 VALUE 8.
           88  C4 VALUE 1 THRU 3 7 THRU 9.
       01  G5 VALUE "ABCD".
           05  H5.
<<             10  I5 PIC XX VALUE "ZZ".
               10  J5 PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C1 DISPLAY "C1".
           IF C2 DISPLAY "C2".
           IF C3 DISPLAY "C3".
           IF C4 DISPLAY "C4".
           DISPLAY I5 "/" J5.
           STOP RUN.
