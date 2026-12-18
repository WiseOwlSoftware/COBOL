      *>--- conformance-case
      *> id: 2002-SR-14_8_46_2-4
      *> rules: [2002-SR-14.8.46.2-4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.46.2 SR4 (VALIDATE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VAL66.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-A PIC 9(3) VALUE 123.
          05 WS-B PIC X(3) VALUE "ABC".
       66 WS-R RENAMES WS-A.
       PROCEDURE DIVISION.
           VALIDATE WS-REC
           DISPLAY WS-A
           DISPLAY WS-B
           DISPLAY WS-R
           STOP RUN.
