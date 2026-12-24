      *>--- conformance-case
      *> id: 2002-SR-13_16_60_2-3
      *> rules: [2002-SR-13.16.60.2-3, 2014-SR-13.18.62.2-4]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.60.2 SR3 (VALIDATE-STATUS clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VSTAT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC.
           05  NUM                PIC 99.
       01  STAT                   PIC X
               VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AB" TO REC
           MOVE "N" TO STAT
           VALIDATE REC
           DISPLAY STAT
           STOP RUN.
