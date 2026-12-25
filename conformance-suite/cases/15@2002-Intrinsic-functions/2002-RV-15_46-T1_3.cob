      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_3
      *> rules: [2014-RV-15.6-T22.56, 2002-RV-15.54-p1,
      *>    2002-RV-15.54-p2, 2014-RV-15.62-p1, 2014-RV-15.62-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> NUMVAL returns the numeric value a national argument
      *> represents (§2002:15.54 p1 and p2), leading and trailing
      *> spaces ignored. Of type integer the line is 13.0; of type
      *> national the COMPUTE is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NUMVNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 999V9.
       01 E PIC ZZ9.9.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION NUMVAL(N" 12.5 ") + 1
           MOVE R TO E
           DISPLAY E
           STOP RUN.
