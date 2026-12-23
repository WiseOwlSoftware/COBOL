      *>--- conformance-case
      *> id: 2002-SR-13_14_2-20
      *> rules: [2002-SR-13.14.2-20, 2014-SR-13.16.2-22,
      *>    2014-FMT-13.18.33.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR20 (Data description entry). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RENTHRU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  A PIC X(2) VALUE "AB".
           05  B PIC X(2) VALUE "CD".
           05  C PIC X(2) VALUE "EF".
       66  R-THROUGH RENAMES A THROUGH B.
       66  R-THRU    RENAMES B THRU C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" R-THROUGH "]"
           DISPLAY "[" R-THRU "]"
           STOP RUN.
