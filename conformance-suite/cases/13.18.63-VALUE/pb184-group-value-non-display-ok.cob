      *>--- conformance-case
      *> id: pb184-group-value-non-display-ok
      *> rules: [SR-13.18.63.3-14, GR-13.18.63.4-5,
      *>    2014-SR-13.18.63.2-13, 2002-SR-13.16.61.2-12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      * The control of pb184-group-value-non-display: the same program
      * without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C291091E9D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GV VALUE "40537".
          05 GB PIC 9 OCCURS 5.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "DONE"
           STOP RUN.
