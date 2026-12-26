      *>--- conformance-case
      *> id: 2002-SR-14_8_24_2-11
      *> rules: [2002-SR-14.8.24.2-11, 2014-SR-14.9.24.2-13, 2014-GR-14.9.24.3-11,
      *>    2002-GR-14.8.24.3-6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.2 SR11 (MOVE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC.
           05 A PIC X(3) VALUE "AAA".
           05 B PIC 9(3) VALUE 123.
           05 C PIC X(3) VALUE "CCC".
       01 DST.
           05 B PIC 9(5) VALUE 0.
           05 A PIC X(3) VALUE SPACES.
           05 D PIC X(3) VALUE "DDD".
       01  B-E1 PIC ZZZZ9.
       PROCEDURE DIVISION.
           MOVE CORRESPONDING SRC TO DST
           DISPLAY A OF DST
           MOVE B OF DST TO B-E1
           DISPLAY B-E1
           DISPLAY D OF DST
           STOP RUN.
