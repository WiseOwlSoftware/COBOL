      *>--- conformance-case
      *> id: pb184-group-value-subordinate-value-ok
      *> rules: [SR-13.18.63.3-13, 2002-SR-13.16.61.2-11,
      *>    2014-SR-13.18.63.2-12, 1985-GR-VI.5.15.6-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      * The control of pb184-group-value-subordinate-value: the same
      * program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C25E32E63B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "ABCD".
          05 A PIC X(2).
          05 B PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY GV
           STOP RUN.
