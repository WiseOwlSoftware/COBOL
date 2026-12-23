      *>--- conformance-case
      *> id: 2002-FMT-8_8_4_2_4_1
      *> rules: [2002-FMT-8.8.4.2.4.1, 2014-FMT-8.8.4.2.4.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.8.4.2.4.1 (Abbreviated combined relation conditions).
      *> An output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2002 pilot
      *> by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABFMT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 5.
       01  WN PIC N(2) VALUE N"AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> extended-relational-operator alternative (5 > 1 AND 5 >= 5).
           IF A > 1 AND >= 5 DISPLAY "E1 TRUE" ELSE DISPLAY "E1 FALSE".
      *> 5 > 1 AND 5 >= 6 -> F.
           IF A > 1 AND GREATER THAN OR EQUAL TO 6
               DISPLAY "E2 TRUE" ELSE DISPLAY "E2 FALSE".
      *> 5 > 1 AND 5 <= 4 -> F.
           IF A > 1 AND <= 4 DISPLAY "E3 TRUE" ELSE DISPLAY "E3 FALSE".
      *> extended operator carried: 5 >= 9 OR 5 >= 3 -> T.
           IF A >= 9 OR 3 DISPLAY "E4 TRUE" ELSE DISPLAY "E4 FALSE".
      *> NOT alternative, logical (GR2c): (5 > 1) AND NOT (5 > 5) -> T.
           IF A > 1 AND NOT 5 DISPLAY "N1 TRUE" ELSE DISPLAY "N1 FALSE".
      *> (5 = 5) AND NOT (5 = 5) -> F.
           IF A = 5 AND NOT 5 DISPLAY "N2 TRUE" ELSE DISPLAY "N2 FALSE".
      *> [NOT] simple op, no NOT: 5 = 1 OR 5 < 7 -> T.
           IF A = 1 OR < 7 DISPLAY "S1 TRUE" ELSE DISPLAY "S1 FALSE".
      *> [NOT] simple op with NOT: (5 > 1) AND (5 NOT < 6) -> F.
           IF A > 1 AND NOT < 6 DISPLAY "S2 TRUE"
           ELSE DISPLAY "S2 FALSE".
      *> national relation condition abbreviated: "AB" = "XX" OR "AB".
           IF WN = N"XX" OR N"AB" DISPLAY "W1 TRUE"
           ELSE DISPLAY "W1 FALSE".
           STOP RUN.
