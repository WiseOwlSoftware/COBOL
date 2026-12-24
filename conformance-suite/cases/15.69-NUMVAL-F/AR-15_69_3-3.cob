      *>--- conformance-case
      *> id: AR-15_69_3-3
      *> rules: [AR-15.69.3-3, RV-15.69.1-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-3]
      *> source-format: fixed
      *>---
      *> §2023:15.69.3 AR3 (NUMVAL-F function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:15.69.3 AR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVALF.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R1  PIC .9(30).
       01  R2  PIC 9(4).
       01  R3  PIC 9(4).
       01  R2-E PIC ZZZ9.
       01  R3-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE R1 = FUNCTION NUMVAL-F
               ("1234567890123456789012345678901234E-30") - 1234
           DISPLAY R1
           COMPUTE R2 = FUNCTION NUMVAL-F
               ("1234567890123456789012345678901234E-30")
           MOVE R2 TO R2-E
           DISPLAY R2-E
           COMPUTE R3 = FUNCTION NUMVAL-F(" -1.5E+2 ") * -1
           MOVE R3 TO R3-E
           DISPLAY R3-E
           STOP RUN.
