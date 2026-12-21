      *>--- conformance-case
      *> id: GR-14_6_13_2-2
      *> rules: [GR-14.6.13.2-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.2 GR2 (Exception condition handling). An output
      *> test: the program must translate and run at 2023 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 2023 hand audit of
      *> the API drafts (checked against the 2023 text, §2023:14.6.13.2
      *> GR2) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-INCOMPATIBLE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DATAINC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-ALPHA PIC X(3) VALUE "A1B".
       01 W-NUM REDEFINES W-ALPHA PIC 9(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF W-NUM IS NUMERIC
               DISPLAY "NUMERIC"
           ELSE
               DISPLAY "NOT NUMERIC"
           END-IF
           DISPLAY "CONTINUED"
           STOP RUN.
