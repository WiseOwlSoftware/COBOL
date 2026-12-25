      *>--- conformance-case
      *> id: value-later-literals-comply-ok
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2, 1985-SR-VI.5.15.3-3,
      *>    1985-GR-VI.5.15.4-1, SR-13.18.63.3-4,
      *>    2014-SR-13.18.63.2-4, 2002-SR-13.16.61.2-4,
      *>    SR-13.18.63.3-26, 2014-SR-13.18.63.2-21,
      *>    2002-SR-13.16.61.2-18, 1985-GR-VI.5.15.5-2,
      *>    SR-13.18.63.3-13, 2014-SR-13.18.63.2-12,
      *>    2002-SR-13.16.61.2-11, 1985-GR-VI.5.15.6-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of value-second-literal-out-of-range,
      *> value-second-literal-nonnumeric, value-second-literal-numeric,
      *> value-second-range-descends and
      *> value-two-levels-below-a-group-value: every literal of each
      *> clause complies, and no item within G5 has a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VJC.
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
