      *>--- conformance-case
      *> id: 2014-SR-13_16_2-9-3-ok
      *> rules: [2014-SR-13.16.2-9, SR-13.16.3-9, 2002-SR-13.14.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_16_2-9-3: the entry has a PICTURE
      *> clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S9TF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A PIC X(2) OCCURS 2 VALUE "AB" "CD" FROM (1).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "OK".
           STOP RUN.
