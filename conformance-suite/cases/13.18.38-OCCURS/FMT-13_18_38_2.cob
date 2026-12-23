      *>--- conformance-case
      *> id: FMT-13_18_38_2
      *> rules: [FMT-13.18.38.2, GR-8.5.1.3.3-p1, GR-8.5.1.3.3-p2,
      *>    GR-8.5.1.7-p1, GR-8.5.1.8-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.2 (OCCURS clause). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T1.
           05  E1 OCCURS 3 TIMES
                  ASCENDING KEY IS K1
                  INDEXED BY X1.
               10  K1 PIC 9.
               10  V1 PIC X.
       01  N   PIC 9 VALUE 2.
       01  L   PIC 9.
       01  T2.
           05  E2 OCCURS 1 TO 5 TIMES DEPENDING ON N PIC X.
       01  L-E PIC X.
       PROCEDURE DIVISION.
           MOVE "1A2B3C" TO T1
           SEARCH ALL E1
               AT END DISPLAY "NF"
               WHEN K1 (X1) = 2
                   DISPLAY V1 (X1)
           END-SEARCH
           MOVE ALL "Z" TO T2
           DISPLAY T2
           MOVE 4 TO N
           MOVE FUNCTION LENGTH (T2) TO L
           MOVE L TO L-E
           DISPLAY L-E
           STOP RUN.
