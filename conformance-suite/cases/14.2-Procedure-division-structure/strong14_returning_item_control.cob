      *>--- conformance-case
      *> id: strong14_returning_item_control
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of strong14-returning-not-in-linkage and of
      *> strong14-returning-redefines: the returning item is a level 01
      *> entry of the linkage section without a REDEFINES clause. Its
      *> value is not shown: the called program sets none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14RTCS" AS NESTED RETURNING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTCS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L PIC X(4).
       PROCEDURE DIVISION RETURNING L.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14RTCS.
       END PROGRAM S14RTCM.
