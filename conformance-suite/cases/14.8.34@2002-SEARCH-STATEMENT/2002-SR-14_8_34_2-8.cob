      *>--- conformance-case
      *> id: 2002-SR-14_8_34_2-8
      *> rules: [2002-SR-14.8.34.2-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.34.2 SR8 (SEARCH statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 5 TIMES
                 ASCENDING KEY IS K
                 INDEXED BY IX.
             10 K PIC 99.
             10 V PIC X.
       01 TARGET PIC 99 VALUE 30.
       01 OFS PIC 99 VALUE 10.
       01 MISS PIC 99 VALUE 25.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "10A20B30C40D50E" TO TBL
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (IX) = TARGET + OFS
                   DISPLAY "FOUND " V (IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (IX) = TARGET
                   DISPLAY "FOUND " V (IX)
           END-SEARCH
           SEARCH ALL ENT
               AT END DISPLAY "NOT FOUND"
               WHEN K (IX) = MISS
                   DISPLAY "FOUND " V (IX)
           END-SEARCH
           STOP RUN.
