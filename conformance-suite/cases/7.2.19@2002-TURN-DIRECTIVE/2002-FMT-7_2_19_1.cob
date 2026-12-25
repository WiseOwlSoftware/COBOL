      *>--- conformance-case
      *> id: 2002-FMT-7_2_19_1
      *> rules: [2002-FMT-7.2.19.1, 2014-FMT-7.3.20.1,
      *>    2002-SR-7.2.19.2-3, 2014-SR-7.3.20.2-3]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.19.1 (TURN directive). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TURNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 9 VALUE 3.
       01  A-E PIC X.
       01  B-E PIC X.
       PROCEDURE DIVISION.
       >>TURN EC-SIZE EC-BOUND-SUBSCRIPT CHECKING ON WITH LOCATION
           ADD 1 TO A
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-ADD
           MOVE A TO A-E
           DISPLAY A-E
       >>TURN EC-SIZE CHECKING OFF
           ADD 2 TO B
               ON SIZE ERROR DISPLAY "SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "NO ERROR"
           END-ADD
           MOVE B TO B-E
           DISPLAY B-E
           STOP RUN.
