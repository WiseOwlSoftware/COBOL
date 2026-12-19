      *>--- conformance-case
      *> id: SR-13_16_3-13
      *> rules: [SR-13.16.3-13]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.16.3 SR13 (Data description entry). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTREC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CONST CONSTANT RECORD.
           05  C-A     PIC X(3) VALUE "ABC".
           05  C-B     PIC 9(2) VALUE 42.
           05  C-C     PIC X(4) VALUE "WXYZ".
       01  C-B-E PIC Z9.
       PROCEDURE DIVISION.
           DISPLAY C-A
           MOVE C-B TO C-B-E
           DISPLAY C-B-E
           DISPLAY C-C
           DISPLAY WS-CONST
           STOP RUN.
