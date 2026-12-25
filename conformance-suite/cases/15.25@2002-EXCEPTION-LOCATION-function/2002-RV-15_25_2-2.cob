      *>--- conformance-case
      *> id: 2002-RV-15_25_2-2
      *> rules: [2002-RV-15.25.2-2, 2014-RV-15.27-p1, 2014-RV-15.27.2-2,
      *>    2014-GR-14.6.12.1-p2, 2002-GR-14.5.12.1-p2]
      *> accept: [2002, 2014]
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2002:15.25.2 RV2 (EXCEPTION-LOCATION function). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * EXCEPTION-LOCATION WITH THE TURN LOCATION OPTION
       >>TURN EC-ALL CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N   PIC 9 VALUE 9.
       01 L   PIC 9(4).
       01 LOC PIC X(80).
       01  L-E PIC ZZZ9.
       PROCEDURE DIVISION.
       S1 SECTION.
       P1.
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-LOCATION) TO L
           MOVE L TO L-E
           DISPLAY L-E
           ADD 5 TO N
               ON SIZE ERROR CONTINUE
           END-ADD
           MOVE FUNCTION EXCEPTION-LOCATION TO LOC
           DISPLAY LOC(1:17)
           STOP RUN.
