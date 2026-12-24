      *>--- conformance-case
      *> id: 2002-RV-15_68_3-1-2
      *> rules: [2002-RV-15.68.3-1, 2014-RV-15.78.3-1]
      *> accept: [2002, 2014]
      *> requires: [arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> §2002:15.68.3 RV1 (SQRT function). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2002 w4 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:15.68.3 RV1: argument-1 is not rounded under ARITHMETIC IS STANDARD. Argument 1 + 3E-31 is a 32-digit standard intermediate; rounded to 31 digits (§2002:8.8.1.3.1.3 situation 2) it would be 1 and the root 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SQRTNR.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = (FUNCTION SQRT (1 + 3 * 10 ** -31) - 1)
                       * 10 ** 31
           IF R > 0
               DISPLAY "NOT ROUNDED"
           ELSE
               DISPLAY "ROUNDED"
           END-IF
           STOP RUN.
