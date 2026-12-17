      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_15
      *> rules: [2002-GR-14.5.12.1.5-T14.15]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 15 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-PTR-NULL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTRNUL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 B PIC X(4) BASED.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ECH SECTION.
           USE AFTER EXCEPTION CONDITION EC-DATA-PTR-NULL.
       ECH-P.
           DISPLAY "CAUGHT"
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           SET ADDRESS OF B TO NULL
           MOVE B TO W
           DISPLAY "NOT CAUGHT"
           STOP RUN.
