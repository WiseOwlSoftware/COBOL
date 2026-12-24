      *>--- conformance-case
      *> id: 2002-FMT-13_16_47_1
      *> rules: [FMT-13.18.49.2, 2002-FMT-13.16.47.1,
      *>    2014-FMT-13.18.49.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.47.1 (SAME AS clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> §2023:13.18.49.2 is the same format. Fails if B or M is refused
      *> or has another size.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMEAS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5).
       01 B SAME AS A.
       01 N PIC 9(3).
       01 M SAME AS N.
       01  M-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE "HELLO WORLD" TO B
           DISPLAY B
           MOVE 12345 TO M
           MOVE M TO M-E
           DISPLAY M-E
           STOP RUN.
