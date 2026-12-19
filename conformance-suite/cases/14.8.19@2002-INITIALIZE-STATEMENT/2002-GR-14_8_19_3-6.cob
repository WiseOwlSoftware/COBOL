      *>--- conformance-case
      *> id: 2002-GR-14_8_19_3-6
      *> rules: [2002-GR-14.8.19.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.19.3 GR6 (INITIALIZE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC X(3) VALUE "ABC".
          05 N PIC 9(3) VALUE 123.
       01 G2.
          05 B PIC X(3).
          05 M PIC 9(3).
       01  N-E PIC ZZ9.
       01  M-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "XYZ" TO A
           MOVE 999 TO N
           INITIALIZE G1 ALL TO VALUE
           MOVE N TO N-E
           DISPLAY A "|" N-E
           MOVE "QQQ" TO B
           MOVE 777 TO M
           INITIALIZE G2
           MOVE M TO M-E
           DISPLAY "[" B "]" M-E
           STOP RUN.
