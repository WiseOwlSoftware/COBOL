      *>--- conformance-case
      *> id: 2002-RV-15_73-p2
      *> rules: [2002-RV-15.66-p2, 2014-RV-15.76-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of SIGN (§2002:15.66 p2): SIGN (5) + 6 stands as
      *> argument-1 of MOD, which shall be an integer. Of type numeric
      *> the reference is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIGNTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION MOD(FUNCTION SIGN(5) + 6, 4)
           MOVE N TO N-E
           DISPLAY N-E
           STOP RUN.
