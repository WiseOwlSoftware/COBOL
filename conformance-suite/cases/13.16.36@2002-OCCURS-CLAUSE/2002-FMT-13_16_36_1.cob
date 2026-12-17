      *>--- conformance-case
      *> id: 2002-FMT-13_16_36_1
      *> rules: [2002-FMT-13.16.36.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.36.1 (OCCURS clause). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCC1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 3.
       01 T.
          05 E PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N
                INDEXED BY I.
       01 F.
          05 G PIC 9 OCCURS 3 TIMES ASCENDING KEY IS G
                INDEXED BY J.
       PROCEDURE DIVISION.
           MOVE "ABC" TO T
           DISPLAY T
           DISPLAY E (2)
           MOVE "135" TO F
           SEARCH ALL G
               AT END DISPLAY "NOT FOUND"
               WHEN G (J) = 3 DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
