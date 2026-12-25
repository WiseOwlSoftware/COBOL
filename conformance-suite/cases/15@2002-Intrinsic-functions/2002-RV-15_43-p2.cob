      *>--- conformance-case
      *> id: 2002-RV-15_43-p2
      *> rules: [2014-RV-15.56-p2, 2002-RV-15.48-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of MEAN (§2002:15.48 p2): it is an arithmetic
      *> operand and gives the fraction its value has. The mean of 1
      *> and 2 is 1.5. Of type integer the first line is 1.0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MEANTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.9.
       01 Y PIC Z9.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION MEAN(1 2)
           DISPLAY X
           COMPUTE Y = FUNCTION MEAN(2 4 6) + 1
           DISPLAY Y
           IF FUNCTION MEAN(1 2) = 1.5
              DISPLAY "NUMERIC COMPARE OK"
           ELSE
              DISPLAY "NUMERIC COMPARE BAD"
           END-IF
           STOP RUN.
