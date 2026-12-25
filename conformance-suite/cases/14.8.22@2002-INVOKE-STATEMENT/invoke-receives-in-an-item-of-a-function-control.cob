      *>--- conformance-case
      *> id: invoke-receives-in-an-item-of-a-function-control
      *> rules: [2002-SR-14.8.22.2-19, 2002-SR-14.8.22.2-21,
      *>    2014-SR-14.9.22.2-20, 2014-SR-14.9.22.2-22,
      *>    SR-14.9.23.3-20, SR-14.9.23.3-22]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of invoke-reference-to-a-formal-of-a-function and
      *> of invoke-returning-a-formal-of-a-function: both statements
      *> receive in W, an item of the function that is no formal
      *> parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. X5RC3.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. PUT-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-A PIC X(4).
       PROCEDURE DIVISION USING L-A.
           MOVE "PUT." TO L-A.
       END METHOD PUT-IT.
       IDENTIFICATION DIVISION.
       METHOD-ID. FETCH-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L-R PIC X(4).
       PROCEDURE DIVISION RETURNING L-R.
           MOVE "GOT." TO L-R.
       END METHOD FETCH-IT.
       END FACTORY.
       END CLASS X5RC3.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. X5RF3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS X5RC3.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01  P PIC X(4).
       01  R PIC X(8).
       PROCEDURE DIVISION USING P RETURNING R.
       FN-PARA.
           MOVE P TO R.
           INVOKE X5RC3 "PUT-IT" USING BY REFERENCE W
           MOVE W TO R (5:4)
           INVOKE X5RC3 "FETCH-IT" RETURNING W
           MOVE W TO R (1:4)
           GOBACK.
       END FUNCTION X5RF3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5RP3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION X5RF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ARGU".
       01  B PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION X5RF3 (A) TO B
           DISPLAY B
           DISPLAY A
           STOP RUN.
       END PROGRAM X5RP3.
