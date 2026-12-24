      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_22
      *> rules: [2002-GR-14.5.12.1.5-T14.22, 2014-GR-14.6.12.1.5-T14.27]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 22 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-FLOW-RETURN CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RETEXC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO "SORTWK".
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SORT-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BEFORE RETURN".
           RETURN SORT-FILE
               AT END DISPLAY "AT END"
           END-RETURN.
           DISPLAY "AFTER RETURN".
           STOP RUN.
