      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_105
      *> rules: [2002-GR-14.5.12.1.5-T14.105]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 105 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZDIV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(3) VALUE 10.
       01 B PIC 9(3) VALUE 0.
       01 C PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
           DISPLAY "BEFORE"
           DIVIDE A BY B GIVING C
           DISPLAY "AFTER"
           STOP RUN.
