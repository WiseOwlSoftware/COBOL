      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-p5-legal
      *> rules: [SR-8.3.2.2-p5, 2002-SR-8.3.1.1.1-p5,
      *>    2014-SR-8.3.1.1.1-p5]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 p5 (COBOL words). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DIGNAMES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 1A.
          05 2B PIC 9 VALUE 1.
          05 3C PIC 9 VALUE 2.
       01 4D PIC 9 VALUE 3.
       01 5E.
          05 6F PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       0000 SECTION.
       0001.
           PERFORM 100.
           PERFORM 9000.
           STOP RUN.
       100.
           DISPLAY "P100 " 2B.
       9000 SECTION.
       9001.
           DISPLAY "S9000 " 3C 4D 6F.
