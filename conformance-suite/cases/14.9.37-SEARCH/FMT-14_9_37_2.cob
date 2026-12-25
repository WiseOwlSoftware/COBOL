      *>--- conformance-case
      *> id: FMT-14_9_37_2
      *> rules: [FMT-14.9.37.2, 2014-SR-8.4.1.2.2-5, 2014-FMT-14.9.34.1,
      *>    GR-14.9.37.4-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.2 (SEARCH statement). An output test: the program
      *> must translate and run at 2023 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 5 TIMES ASCENDING KEY IS K INDEXED BY IX.
             10 K PIC 99.
       01 J PIC 99.
       01 CNT PIC 99 VALUE 0.
       01  J-E PIC Z9.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
           PERFORM VARYING J FROM 1 BY 1 UNTIL J > 5
              COMPUTE K(J) = J * 10
           END-PERFORM
           SET IX TO 1
           MOVE 0 TO CNT
           SEARCH ENT VARYING CNT
              AT END DISPLAY "NOT FOUND"
              WHEN K(IX) = 30
                 SET J TO IX
                 MOVE J TO J-E
                 MOVE CNT TO CNT-E
                 DISPLAY "FOUND " J-E " " CNT-E
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
              AT END DISPLAY "NOT FOUND"
              WHEN K(IX) = 99
                 SET J TO IX
                 MOVE J TO J-E
                 DISPLAY "A " J-E
              WHEN K(IX) > 35
                 SET J TO IX
                 MOVE J TO J-E
                 DISPLAY "B " J-E
           END-SEARCH
           SET IX TO 1
           SEARCH ENT
              AT END DISPLAY "NOT FOUND"
              WHEN K(IX) = 55
                 DISPLAY "WRONG"
           END-SEARCH
           SEARCH ALL ENT
              AT END DISPLAY "NOT FOUND"
              WHEN K(IX) = 50
                 SET J TO IX
                 MOVE J TO J-E
                 DISPLAY "ALL " J-E
           END-SEARCH
           STOP RUN.
