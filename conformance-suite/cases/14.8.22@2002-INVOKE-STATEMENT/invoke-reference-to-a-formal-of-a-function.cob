      *>--- conformance-case
      *> id: invoke-reference-to-a-formal-of-a-function
      *> rules: [2002-SR-14.8.22.2-19, 2014-SR-14.9.22.2-20,
      *>    SR-14.9.23.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-receives-in-an-item-of-a-function-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.2 SR19 (§2014:14.9.22.2 SR20, §2023:14.9.23.3
      *> SR20): "If identifier-3 does not reference an
      *> address-identifier, identifier-3 is a receiving operand." "A
      *> formal parameter of a function shall not be used as a
      *> receiving operand." (§2002:13.6.2 SR5, §2014:13.7.2 SR5,
      *> §2023:13.7.3 SR5.) P is the formal parameter of the function
      *> that holds the INVOKE statement, and it is passed by
      *> reference. Fails if the argument is taken as a sending
      *> operand.
       IDENTIFICATION DIVISION.
       CLASS-ID. X5RC1.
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
       END CLASS X5RC1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. X5RF1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS X5RC1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  W PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01  P PIC X(4).
       01  R PIC X(8).
       PROCEDURE DIVISION USING P RETURNING R.
       FN-PARA.
           MOVE P TO R.
<<         INVOKE X5RC1 "PUT-IT" USING BY REFERENCE P
           MOVE W TO R (5:4)
           INVOKE X5RC1 "FETCH-IT" RETURNING W
           MOVE W TO R (1:4)
           GOBACK.
       END FUNCTION X5RF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5RP1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION X5RF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "ARGU".
       01  B PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION X5RF1 (A) TO B
           DISPLAY B
           DISPLAY A
           STOP RUN.
       END PROGRAM X5RP1.
