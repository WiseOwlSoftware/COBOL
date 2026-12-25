      *>--- conformance-case
      *> id: 2002-RV-15_33-T1_4
      *> rules: [2002-RV-15.48-p2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> Type numeric of MEAN (§2002:15.48 p2): it is an arithmetic
      *> operand. The mean of 1 2 3 is 2. Of type alphanumeric the
      *> COMPUTE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 99.
       01  X-E PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION MEAN(1 2 3) + 1
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
