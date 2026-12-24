      *>--- conformance-case
      *> id: pb7912_function_operand_condition_status
      *> rules: [GR-9.1.13.1-p1, 2002-GR-9.1.12-p1,
      *>    GR-14.9.18.4-1, GR-14.9.51.4-5]
      *> accept: {from: 2002}
      *> requires: [A.3-37, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:9.1.13.1 (§2002:9.1.12 and §2014:9.1.12 say the
      *> same of "any applicable USE EXCEPTION procedure"): "The
      *> value of the I-O status is set during the execution of a
      *> CLOSE, DELETE, OPEN, READ, REWRITE, START, UNLOCK or
      *> WRITE statement and prior to the execution of any
      *> imperative statement associated with that input-output
      *> statement or prior to the execution of any applicable
      *> exception processing statements."
      *> The ADVANCING operand of the WRITE is a function whose
      *> GOBACK RAISING sets EC-USER-OOPS to exist in the
      *> statement the function was activated for. The function
      *> is activated during the execution of the WRITE, so the
      *> status is set, unsuccessful, before the declarative
      *> runs. The second WRITE has an alphanumeric function
      *> (§2023:14.9.51.3 SR4) that does the same in its FROM
      *> phrase: the condition is that of the MOVE statement
      *> which the phrase stands for and which precedes the WRITE
      *> (§2023:14.9.51.4 GR5, §2002:14.8.47.3 GR3,
      *> §2014:14.9.47.3 GR3), so the item keeps ??.
      *> Why each leg can fail: the declarative of a propagated
      *> condition is run where the function returns and not by
      *> the statement's guard, so a store the guard alone makes
      *> leaves ?? in the first leg.
       >>TURN EC-USER CHECKING ON
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7912N.
       DATA DIVISION.
       LINKAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION RETURNING N RAISING EC-USER-OOPS.
           MOVE 1 TO N
           GOBACK RAISING EXCEPTION EC-USER-OOPS.
       END FUNCTION PB7912N.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7912X.
       DATA DIVISION.
       LINKAGE SECTION.
       01  X PIC X(4).
       PROCEDURE DIVISION RETURNING X RAISING EC-USER-OOPS.
           MOVE "B" TO X
           GOBACK RAISING EXCEPTION EC-USER-OOPS.
       END FUNCTION PB7912X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7912E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7912N
           FUNCTION PB7912X.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7912E.PRT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT.
       01  PR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-OOPS.
       H-P.
           IF FS = "??" OR FS (1:1) = "0"
               DISPLAY "HANDLED, STATUS " FS
           ELSE
               DISPLAY "HANDLED, UNSUCCESSFUL"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           MOVE "A" TO PR
           DISPLAY "ADVANCING"
           MOVE "??" TO FS
           WRITE PR AFTER ADVANCING PB7912N LINES
           DISPLAY "FROM"
           MOVE "??" TO FS
           WRITE PR FROM PB7912X
           DISPLAY "FS " FS
           CLOSE PRT
           DISPLAY "END " FS
           STOP RUN.
