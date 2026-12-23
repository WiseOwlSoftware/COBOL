*>--- conformance-case
*> id: numval_national_and_mixed_case_signs
*> rules: [AR-15.67.3-1, RV-15.67.4-2, 2002-AR-15.54.2-1, 2014-AR-15.62.2-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
      *> §2023:15.67.3 AR1: argument-1 is alphanumeric or national in one of two formats; CR and DB "shall be the letters 'CR' or
      *> 'DB' in uppercase or lowercase, or a combination of uppercase and lowercase". r2 of §2023:15.67.4: CR, DB and the minus
      *> sign make the value negative.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NVNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC -(3)9.99.
       01 A PIC X(8) VALUE "  12 cR ".
       01 N PIC N(8) VALUE N" 7.25 Db".
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL(A) TO E
           DISPLAY E
           MOVE FUNCTION NUMVAL(N) TO E
           DISPLAY E
           MOVE FUNCTION NUMVAL(N" -  .5 ") TO E
           DISPLAY E
           MOVE FUNCTION NUMVAL("5. +") TO E
           DISPLAY E
           MOVE FUNCTION NUMVAL(N"3cr") TO E
           DISPLAY E
           STOP RUN.
