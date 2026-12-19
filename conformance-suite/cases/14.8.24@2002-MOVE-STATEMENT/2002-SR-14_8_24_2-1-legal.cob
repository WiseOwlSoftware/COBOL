      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-1-legal
      *> rules: [2002-SR-14.8.24.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.24.2 SR1 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MOVCLS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-SRC PIC X(5) VALUE "HELLO".
       01 A-DST PIC X(5) VALUE SPACES.
       01 N-SRC PIC 9(3) VALUE 42.
       01 N-DST PIC 9(5) VALUE ZERO.
       01 X-DST PIC X(3) VALUE SPACES.
       01  N-DST-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A-SRC TO A-DST
           DISPLAY A-DST
           MOVE N-SRC TO N-DST
           MOVE N-DST TO N-DST-E
           DISPLAY N-DST-E
           MOVE N-SRC TO X-DST
           DISPLAY X-DST
           STOP RUN.
