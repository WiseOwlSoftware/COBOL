      *>--- conformance-case
      *> id: 2002-RV-15_54_3-3
      *> rules: [2002-RV-15.54.3-3, 2014-RV-15.62.3-2,
      *>    RV-15.67.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:15.54.3 RV3 (NUMVAL function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVNEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -999.
       PROCEDURE DIVISION.
           COMPUTE E = FUNCTION NUMVAL("12 CR")
           DISPLAY E
           COMPUTE E = FUNCTION NUMVAL(" 5DB")
           DISPLAY E
           COMPUTE E = FUNCTION NUMVAL("- 7")
           DISPLAY E
           COMPUTE E = FUNCTION NUMVAL("34")
           DISPLAY E
           IF FUNCTION NUMVAL("8CR") < 0
              DISPLAY "NEG"
           ELSE
              DISPLAY "NOT NEG"
           END-IF
           STOP RUN.
