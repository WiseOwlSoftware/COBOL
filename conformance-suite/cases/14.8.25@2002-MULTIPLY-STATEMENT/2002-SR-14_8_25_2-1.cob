      *>--- conformance-case
      *> id: 2002-SR-14_8_25_2-1
      *> rules: [2002-SR-14.8.25.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.25.2 SR1 (MULTIPLY statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MULTNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A        PIC 9(3) VALUE 12.
       01  WS-B        PIC 9(3) VALUE 5.
       01  WS-C        PIC 9(4) VALUE 0.
       01  WS-B-E PIC ZZ9.
       01  WS-C-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MULTIPLY WS-A BY WS-B
           MOVE WS-B TO WS-B-E
           DISPLAY WS-B-E
           MULTIPLY WS-A BY WS-B GIVING WS-C
           MOVE WS-C TO WS-C-E
           DISPLAY WS-C-E
           STOP RUN.
