      *>--- conformance-case
      *> id: ec_i_o_permanent_error_of_a_locked_file
      *> rules: [2002-GR-14.5.12.1.5-T14.33, 2014-GR-14.6.12.1.5-T14.43]
      *> accept: [2002, 2014]
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:14.5.12.1.5 and §2014:14.6.12.1.5 Table 14:
      *> "EC-I-O-PERMANENT-ERROR | Fatal | I-O status "3x"". The status
      *> is 38 here: "an OPEN statement is attempted on a file
      *> connector previously closed with lock" (§2002:9.1.12.5 GR6,
      *> §2014:9.1.12.5 GR6). The declarative of the condition runs and
      *> RESUME goes on. A compiler that raises the condition for the
      *> status 35 of an absent file alone does not run it.
       >>TURN EC-I-O-PERMANENT-ERROR CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M17PE38.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m17pe38.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE "--".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       D-1-P.
           DISPLAY FS " " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F WITH LOCK
           DISPLAY "CLOSE " FS
           OPEN INPUT F
           DISPLAY "AFTER THE OPEN"
           STOP RUN.
