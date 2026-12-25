      *>--- conformance-case
      *> id: 2002-RV-15_6-T1_2
      *> rules: [2002-RV-15.54-p2, 2014-RV-15.62-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of NUMVAL (§2002:15.54 p2): it is an arithmetic
      *> operand and gives the fraction its value has. Of type integer
      *> the line is 24.00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 99.99.
       PROCEDURE DIVISION.
           COMPUTE W = FUNCTION NUMVAL("12.50") * 2
           DISPLAY W
           STOP RUN.
