      *>--- conformance-case
      *> id: 2002-FMT-13_16_38_1
      *> rules: [2002-FMT-13.16.38.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.38.1 (PICTURE clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PICTURE IS 9(3) VALUE 42.
       01 B PIC X(5) VALUE "HELLO".
       01 C PIC IS XX VALUE "OK".
       01  A-E PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE A TO A-E
           DISPLAY A-E.
           DISPLAY B.
           DISPLAY C.
           STOP RUN.
