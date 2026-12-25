      *>--- conformance-case
      *> id: pb184-group-value-justified-ok
      *> rules: [SR-13.18.63.3-14, 2002-SR-13.16.61.2-12,
      *>    2014-SR-13.18.63.2-13, 1985-GR-VI.5.15.6-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb184-group-value-justified: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C2417F67EF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GJ VALUE "ABCD".
          05 J1 PIC X(2).
          05 J2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GJ
           STOP RUN.
