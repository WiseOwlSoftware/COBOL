      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-3-2-control
      *> rules: [SR-13.18.63.3-3, 2014-SR-13.18.63.2-3,
      *>    2002-SR-13.16.61.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_63_2-3-2 and
      *> 2014-SR-13_18_63_2-3-3: the item is signed, so both literals
      *> may have a sign. SET LOW-N TO FALSE stores 5, which is within
      *> 1 THRU +9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALTHRUC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC S9(3).
          88 NEG VALUE 1 THRU +9.
          88 LOW-N VALUE 1 WHEN SET TO FALSE IS +5.
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOW-N TO FALSE
           IF N = 5 AND NEG DISPLAY "DONE" END-IF
           STOP RUN.
