      *>--- conformance-case
      *> id: 2002-SR-13_16_56_2-1-legal
      *> rules: [2002-SR-13.16.56.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.56.2 SR1 (TYPEDEF clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TDEF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AMOUNT-T TYPEDEF PIC 9(3).
       01 PAIR-T TYPEDEF STRONG.
          05 P-A PIC X(2).
          05 P-B PIC 9(2).
       01 W-AMT TYPE AMOUNT-T.
       01 W-PAIR TYPE PAIR-T.
       PROCEDURE DIVISION.
           MOVE 7 TO W-AMT
           ADD 5 TO W-AMT
           DISPLAY W-AMT
           MOVE "AB" TO P-A OF W-PAIR
           MOVE 42 TO P-B OF W-PAIR
           DISPLAY P-A OF W-PAIR P-B OF W-PAIR
           STOP RUN.
