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
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test WRONG: REQUIRED is context-sensitive, reserved only in a
      *> screen description entry, elsewhere a user-defined word; but
      *> DISPLAY WS-COUNT shows an unedited numeric item; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CTXREQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REQUIRED        PIC X(5) VALUE "HELLO".
       01  WS-COUNT        PIC 9(2) VALUE 7.
       01  WS-EDIT         PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY REQUIRED
           MOVE "WORLD" TO REQUIRED
           ADD 5 TO WS-COUNT
           DISPLAY REQUIRED
           MOVE WS-COUNT TO WS-EDIT
           DISPLAY WS-EDIT
           STOP RUN.
