      *>--- conformance-case
      *> id: 2002-GR-6_2_6-p2
      *> rules: [2002-GR-6.2.6-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:6.2.6 p2 (Fixed-form reference format). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMNTTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "FIRST".
      *01 WS-X PIC X(5) VALUE "OTHER".
       PROCEDURE DIVISION.
      *    DISPLAY "COMMENT LINE EXECUTED".
      *    STOP RUN.
           DISPLAY "A". *> DISPLAY "B".
           DISPLAY WS-X *> STOP RUN.
           MOVE "LAST" TO WS-X.
           DISPLAY WS-X.
           STOP RUN.
