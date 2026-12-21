      *>--- conformance-case
      *> id: SR-13_16_3-16
      *> rules: [SR-13.16.3-16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR16 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BASEDWS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  C          PIC 9(3) BASED.
       77  N          PIC 9(3) VALUE 42.
       01  B          PIC X(5) BASED.
       01  W          PIC X(5) VALUE "HELLO".
       01  C-E PIC ZZ9.
       PROCEDURE DIVISION.
           SET ADDRESS OF B TO ADDRESS OF W
           DISPLAY B
           SET ADDRESS OF C TO ADDRESS OF N
           MOVE C TO C-E
           DISPLAY C-E
           MOVE "WORLD" TO B
           DISPLAY W
           STOP RUN.
