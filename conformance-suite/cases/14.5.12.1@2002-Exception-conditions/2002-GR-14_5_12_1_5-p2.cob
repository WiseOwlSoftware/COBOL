      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-p2
      *> rules: [2002-GR-14.5.12.1.5-p2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 p2 (Exception conditions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXNAME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 5.
       01 B PIC 9 VALUE 0.
       01 C PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ZD SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       ZD-P.
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DIVIDE A BY B GIVING C
           DISPLAY "NO EXCEPTION"
           STOP RUN.
