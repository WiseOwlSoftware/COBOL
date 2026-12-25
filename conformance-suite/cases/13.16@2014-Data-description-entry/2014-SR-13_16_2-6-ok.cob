      *>--- conformance-case
      *> id: 2014-SR-13_16_2-6-ok
      *> rules: [2014-SR-13.16.2-6, SR-13.16.3-6]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_16_2-6: the same entry with the
      *> level-number 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CR77K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C CONSTANT RECORD PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
