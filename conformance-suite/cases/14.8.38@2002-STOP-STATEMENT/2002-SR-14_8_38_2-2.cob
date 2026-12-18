      *>--- conformance-case
      *> id: 2002-SR-14_8_38_2-2
      *> rules: [2002-SR-14.8.38.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.38.2 SR2 (STOP statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOPST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CODE PIC 9(4) VALUE 0.
       01 WS-TEXT PIC X(5) VALUE "DONE ".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE STOP"
           DISPLAY WS-TEXT
           STOP RUN WITH NORMAL STATUS WS-CODE.
       AFTER-PARA.
           DISPLAY "AFTER STOP"
           STOP RUN.
