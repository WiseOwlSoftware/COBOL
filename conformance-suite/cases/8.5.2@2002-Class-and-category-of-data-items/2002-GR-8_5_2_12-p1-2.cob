      *>--- conformance-case
      *> id: 2002-GR-8_5_2_12-p1-2
      *> rules: [2002-GR-8.5.2.12-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.12 p1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2002 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by
      *> inventory-2002 w3 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PPIMPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PPT TYPEDEF USAGE PROGRAM-POINTER.
       01 PP1 TYPE PPT.
       01 PP2 TYPE PPT.
       PROCEDURE DIVISION.
           SET PP1 TO NULL
           SET PP2 TO PP1
           IF PP1 = PP2
               DISPLAY "PP1 EQUALS PP2"
           ELSE
               DISPLAY "PP1 DIFFERS"
           END-IF
           IF PP2 = NULL
               DISPLAY "PP2 IS NULL"
           ELSE
               DISPLAY "PP2 NOT NULL"
           END-IF
           STOP RUN.
