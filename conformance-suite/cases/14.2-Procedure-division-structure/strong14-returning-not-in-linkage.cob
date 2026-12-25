      *>--- conformance-case
      *> id: strong14-returning-not-in-linkage
      *> rules: [SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: strong14_returning_item_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR5: "Data-name-2 shall be defined as a level 01
      *> entry or level 77 entry in the linkage section." K is a level 01
      *> entry of the working-storage section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "S14RTAS" AS NESTED RETURNING W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RTAS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01 L PIC X(4).
       01 L2 REDEFINES L PIC X(4).
<<     PROCEDURE DIVISION RETURNING K.
       SUB-P.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14RTAS.
       END PROGRAM S14RTAM.
