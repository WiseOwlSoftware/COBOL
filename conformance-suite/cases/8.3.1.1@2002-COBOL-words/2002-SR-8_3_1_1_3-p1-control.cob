      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_3-p1-control
      *> rules: [2002-SR-8.3.1.1.3-p1, 2014-SR-8.3.1.1.3-p1,
      *>    SR-8.3.2.4.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-8_3_1_1_3-p1: the item has a name
      *> that is no reserved word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ADDITION PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
