      *>--- conformance-case
      *> id: 2002-GR-8_3_1-p1
      *> rules: [2002-GR-8.3.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1 p1 (Lexical elements). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 1.
       01 A-B PIC 9 VALUE 7.
       01 X PIC 9.
       01 Y PIC 9.
       01  X-E PIC X.
       01  Y-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X = A-B
           COMPUTE Y = A - B
           MOVE X TO X-E
           DISPLAY X-E
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
