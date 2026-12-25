      *>--- conformance-case
      *> id: 2002-RV-15_32-p2
      *> rules: [2002-RV-15.38.3-1, 2014-RV-15.45.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Value of INTEGER-PART (§2002:15.38.3 RV1): the sign of the
      *> argument times the integer of its absolute value, so -3 for
      *> -3.7. INTEGER, the nearest wrong value, is -4 and gives -4.5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T1532.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -9.9.
       PROCEDURE DIVISION.
           COMPUTE E = FUNCTION INTEGER-PART(-3.7) - 0.5
           DISPLAY E
           STOP RUN.
