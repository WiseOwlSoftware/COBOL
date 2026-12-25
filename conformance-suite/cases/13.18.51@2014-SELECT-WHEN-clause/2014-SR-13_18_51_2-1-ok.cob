      *>--- conformance-case
      *> id: 2014-SR-13_18_51_2-1-ok
      *> rules: [2014-SR-13.18.51.2-1, 2002-SR-13.16.49.2-1,
      *>    SR-13.18.51.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.8]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_51_2-1: the same entry with the
      *> level-number 01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D51L77K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X SELECT WHEN OTHER.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK"
           STOP RUN.
