      *>--- conformance-case
      *> id: 2002-SR-7_2_19_2-2
      *> rules: [2002-SR-7.2.19.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.19.2 SR2 (TURN directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT UNUSED-FILE ASSIGN TO "UNUSED.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  UNUSED-FILE.
       01  UNUSED-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-NUM PIC 9(3) VALUE 5.
       PROCEDURE DIVISION.
       >>TURN EC-I-O UNUSED-FILE CHECKING ON
       >>TURN EC-SIZE CHECKING ON
           ADD 7 TO WS-NUM
           DISPLAY "NUM=" WS-NUM
           DISPLAY "TURN ACCEPTED"
           STOP RUN.
