      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_12
      *> rules: [2002-GR-14.5.12.1.5-T14.12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 12 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N(3).
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("ABC") TO N
           MOVE FUNCTION DISPLAY-OF(N) TO X
           DISPLAY X
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO EC"
           ELSE
              DISPLAY FUNCTION EXCEPTION-STATUS
           END-IF
           STOP RUN.
