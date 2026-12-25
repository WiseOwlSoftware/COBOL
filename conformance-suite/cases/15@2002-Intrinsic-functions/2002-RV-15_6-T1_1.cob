      *>--- conformance-case
      *> id: 2002-RV-15_6-T1_1
      *> rules: [2002-RV-15.47-T1.4, 2014-RV-15.55-T1.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of MAX for integer arguments (§2002:15.47 Table 1
      *> row 4): it stands as the argument of FACTORIAL, which shall be
      *> an integer. Of type numeric the reference is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE X = FUNCTION FACTORIAL(FUNCTION MAX(3 2))
           MOVE X TO X-E
           DISPLAY X-E
           STOP RUN.
