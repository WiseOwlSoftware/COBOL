      *>--- conformance-case
      *> id: 2002-FMT-15_41_1
      *> rules: [2002-FMT-15.41.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.41.1 (LOCALE-DATE function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCDT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DATE     PIC X(8) VALUE "20020315".
       01  WS-R1       PIC X(80).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE ( WS-DATE ) TO WS-R1
           DISPLAY "ACCEPTED"
           STOP RUN.
