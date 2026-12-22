      *>--- conformance-case
      *> id: 2014-FMT-8_8_4_2_4_1
      *> rules: [2014-FMT-8.8.4.2.4.1, 2014-SR-8.8.4.2.4-1,
      *>    2014-SR-8.8.4.2.4-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.8.4.2.4.1 (Abbreviated combined relation conditions).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ORNOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 5.
       PROCEDURE DIVISION.
       P-1.
           IF X < 3 OR NOT 5 DISPLAY "1T" ELSE DISPLAY "1F".
           IF X < 3 OR NOT 9 DISPLAY "2T" ELSE DISPLAY "2F".
           IF X = 1 OR >= 5 DISPLAY "3T" ELSE DISPLAY "3F".
           IF X = 1 OR IS NOT GREATER THAN 4 DISPLAY "4T"
               ELSE DISPLAY "4F".
           STOP RUN.
