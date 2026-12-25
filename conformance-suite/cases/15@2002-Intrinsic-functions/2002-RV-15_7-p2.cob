      *>--- conformance-case
      *> id: 2002-RV-15_7-p2
      *> rules: [2002-RV-15.6-T1.2, 2014-RV-15.7-T1.2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of ABS for a numeric argument (§2002:15.6 Table 1
      *> row 2): it is an arithmetic operand and gives the fraction its
      *> value has. Of type integer the first line is 2.0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ABSNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9V9 VALUE 0.
       01 E PIC 9.9.
       PROCEDURE DIVISION.
           COMPUTE E = FUNCTION ABS(-2.5)
           DISPLAY E
           COMPUTE R = FUNCTION ABS(-2.5) * 2
           MOVE R TO E
           DISPLAY E
           IF FUNCTION ABS(-2.5) > 2
               DISPLAY "GT"
           ELSE
               DISPLAY "LE"
           END-IF
           STOP RUN.
