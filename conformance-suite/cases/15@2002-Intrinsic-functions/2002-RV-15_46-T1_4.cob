      *>--- conformance-case
      *> id: 2002-RV-15_46-T1_4
      *> rules: [2002-RV-15.47-T1.6, 2014-RV-15.55-T1.6]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type numeric of MAX for numeric arguments some of which are
      *> integers (§2002:15.47 Table 1 row 6): the greatest of 1.5 2.5
      *> 0.25 is 2.5 and that of 1 0.75 1.25 is 1.25. Of type integer
      *> the fractions are lost.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9V99.
       01 E PIC 9.99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MAX(1.5 2.5 0.25)
           MOVE R TO E
           DISPLAY E
           COMPUTE R = FUNCTION MAX(1 0.75 1.25) + 0.5
           MOVE R TO E
           DISPLAY E
           STOP RUN.
