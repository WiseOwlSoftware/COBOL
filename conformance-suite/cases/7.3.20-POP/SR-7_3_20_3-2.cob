      *>--- conformance-case
      *> id: SR-7_3_20_3-2
      *> rules: [SR-7.3.20.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:7.3.20.3 SR2 (POP directive). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. POPDIR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "FIRST".
       PROCEDURE DIVISION.
       >>PUSH CALL-CONVENTION
       >>CALL-CONVENTION COBOL
           DISPLAY WS-A
       >>POP CALL-CONVENTION
           MOVE "AFTER" TO WS-A
           DISPLAY WS-A
           STOP RUN.
