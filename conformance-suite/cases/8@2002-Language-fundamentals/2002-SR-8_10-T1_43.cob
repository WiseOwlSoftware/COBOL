      *>--- conformance-case
      *> id: 2002-SR-8_10-T1_43
      *> rules: [2002-SR-8.10-T1.43]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.10 Table 1 row 43 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REQUIRED        PIC X(5) VALUE "HELLO".
       01  WS-COUNT        PIC 9(2) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY REQUIRED
           MOVE "WORLD" TO REQUIRED
           ADD 5 TO WS-COUNT
           DISPLAY REQUIRED
           DISPLAY WS-COUNT
           STOP RUN.
