      *>--- conformance-case
      *> id: SR-13_5_3-1
      *> rules: [SR-13.5.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.5.3 SR1 (Working-storage section). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WSTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(3) VALUE 5.
       01 WS-B PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           ADD 10 TO WS-A
           DISPLAY WS-A
           DISPLAY WS-B
           CALL "SUB1"
           CALL "SUB1"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO CNT
           DISPLAY CNT
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM WSTEST.
