      *>--- conformance-case
      *> id: 2014-GR-7_3_15_3-5
      *> rules: [GR-7.3.17.4-5, 2014-GR-7.3.15.3-5, 2014-RV-15.85.3-1,
      *>    2014-GR-7.1-T1.12, RV-15.92.4-1]
      *> accept: {from: 2014}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:7.3.15.3 GR5 (§2023:7.3.17.4 GR5): "When OFF is specified
      *> or implied, a standard numeric time form value shall be greater
      *> than or equal to zero and less than 86,400." S4L5B follows a
      *> written OFF, and before it S4L5 follows one with ON.
      *> In S4L5B FORMATTED-TIME gives 235959 for 86399; for 86400 the
      *> argument is incorrect: EC-ARGUMENT-FUNCTION, whose checking is
      *> on, exists and the declarative shows CAUGHT.
      *> TEST-FORMATTED-DATETIME gives 0 for a valid time and the
      *> position of the first wrong character for another: 5 for 235960,
      *> whose seconds are not "less than 60" (GR7). In S4L5, under ON,
      *> both 86400 and 235960 are valid (GR4, GR6).
      *> Fails if a written OFF does not end the effect of the ON before
      *> it, or if ON keeps the bound of OFF.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4L5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       01 T PIC 9.
       01 E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86400) TO R.
           DISPLAY "ON 86400 " R.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235960").
           MOVE T TO E.
           DISPLAY "ON 235960 " E.
           CALL "S4L5B".
           STOP RUN.
       END PROGRAM S4L5.
       >>LEAP-SECOND OFF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S4L5B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6).
       01 T PIC 9.
       01 E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86399) TO R.
           DISPLAY "OFF 86399 " R.
           DISPLAY "OFF 86400".
           MOVE FUNCTION FORMATTED-TIME("hhmmss" 86400) TO R.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235959").
           MOVE T TO E.
           DISPLAY "OFF 235959 " E.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME
               ("hhmmss" "235960").
           MOVE T TO E.
           DISPLAY "OFF 235960 " E.
           GOBACK.
       END PROGRAM S4L5B.
