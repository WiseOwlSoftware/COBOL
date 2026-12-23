      *>--- conformance-case
      *> id: objects_9_3_1-p1
      *> rules: [GR-9.3.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:9.3.1 (Objects): an object is data together with the
      *> methods that operate on it.
       IDENTIFICATION DIVISION.
       CLASS-ID. CTR INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VAL PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9.
       PROCEDURE DIVISION USING N.
           MOVE N TO VAL.
       END METHOD SETV.
       IDENTIFICATION DIVISION.
       METHOD-ID. GETV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9.
       PROCEDURE DIVISION RETURNING R.
           MOVE VAL TO R.
       END METHOD GETV.
       END OBJECT.
       END CLASS CTR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINX3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE CTR.
       01 B USAGE OBJECT REFERENCE CTR.
       01 X PIC 9.
       01  X-E PIC X.
       PROCEDURE DIVISION.
           INVOKE CTR "NEW" RETURNING A.
           INVOKE CTR "NEW" RETURNING B.
           MOVE 1 TO X.
           INVOKE A "SETV" USING X.
           MOVE 2 TO X.
           INVOKE B "SETV" USING X.
           INVOKE A "GETV" RETURNING X.
           MOVE X TO X-E
           DISPLAY X-E.
           INVOKE B "GETV" RETURNING X.
           MOVE X TO X-E
           DISPLAY X-E.
           GOBACK.
       END PROGRAM MAINX3.
