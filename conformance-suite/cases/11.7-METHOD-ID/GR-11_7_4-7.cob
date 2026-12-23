      *>--- conformance-case
      *> id: GR-11_7_4-7
      *> rules: [GR-11.7.4-7, 2014-GR-11.7.3-7, 2014-FMT-12.3.7.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.7.4 GR7 (METHOD-ID paragraph). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:11.7.4 GR7) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. Acct INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STORED PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SET PROPERTY AMT.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  NEWVAL-E PIC ZZ9.
       LINKAGE SECTION.
       01 NEWVAL PIC 9(3).
       PROCEDURE DIVISION USING NEWVAL.
           MOVE NEWVAL TO NEWVAL-E
           DISPLAY "SET " NEWVAL-E
           COMPUTE STORED = NEWVAL + 100
           GOBACK.
       END METHOD.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY AMT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 OUTVAL PIC 9(3).
       PROCEDURE DIVISION RETURNING OUTVAL.
           MOVE STORED TO OUTVAL
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Acct.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Acct
           PROPERTY AMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OBJ USAGE OBJECT REFERENCE Acct.
       PROCEDURE DIVISION.
           INVOKE Acct "New" RETURNING OBJ
           MOVE 5 TO AMT OF OBJ
           DISPLAY AMT OF OBJ
           STOP RUN.
       END PROGRAM MAINPROG.
