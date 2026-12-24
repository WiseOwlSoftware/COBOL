      *>--- conformance-case
      *> id: rv_exception_file_after_raising_last
      *> rules: [RV-15.28.1-p1, RV-15.29.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 15.28.1 and 15.29.1: the value is the I-O status
      *> and file-name of the file connector associated with the last
      *> exception status, also after GOBACK RAISING LAST EXCEPTION and
      *> PROPAGATE ON (RV1 c). A RAISING phrase that names an EC-I-O
      *> exception-name gives two spaces (RV1 b).
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EXLAST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC ZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE) TO L
           DISPLAY "[" FUNCTION EXCEPTION-FILE "]" L
           MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-FILE-N) TO L
           IF FUNCTION EXCEPTION-FILE-N = FUNCTION NATIONAL-OF(
               FUNCTION EXCEPTION-FILE)
               DISPLAY "NATIONAL-SAME" L
           ELSE
               DISPLAY "NATIONAL-DIFFERS" L
           END-IF
           DISPLAY FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M SECTION.
       MP.
      *> GOBACK RAISING LAST names no exception-name: RV1 c).
           CALL "SUBL"
      *> GOBACK RAISING EXCEPTION names one: RV1 b), two spaces.
           CALL "SUBN"
      *> PROPAGATE ON acts as GOBACK RAISING LAST EXCEPTION: RV1 c).
           CALL "SUBP"
           STOP RUN.
       END PROGRAM EXLAST.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Miss-F ASSIGN TO "nosuch.dat" FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD Miss-F.
       01 R PIC X.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           DISPLAY "SUB " FUNCTION EXCEPTION-FILE.
           GOBACK RAISING LAST EXCEPTION.
       END DECLARATIVES.
       M SECTION.
       MP.
           OPEN INPUT Miss-F
           GOBACK.
       END PROGRAM SUBL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBN.
       PROCEDURE DIVISION.
           GOBACK RAISING EXCEPTION EC-I-O-AT-END.
       END PROGRAM SUBN.
       >>PROPAGATE ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT Prop-F ASSIGN TO "nosuch2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD Prop-F.
       01 R PIC X.
       PROCEDURE DIVISION.
           OPEN INPUT Prop-F
           GOBACK.
       END PROGRAM SUBP.
