      *>--- conformance-case
      *> id: pb7948_specifier_of_the_same_kind_ignored
      *> rules: [SR-8.3.2.2-p3, 2002-SR-8.3.1.1.1-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7948 - 8.3.2.2 (COBOL-2002 and 2014: 8.3.1.1.1):
      *> "Within a source element, a given user-defined word may be
      *> used as only one type of user-defined word". The rule that
      *> ignores a specifier is of its own kind: 12.3.8.3 rule 11 of a
      *> function-specifier that names "the function definition in
      *> which this REPOSITORY paragraph is specified", rule 15 of a
      *> program-specifier that names the program definition
      *> (COBOL-2002: 12.2.7.2; COBOL-2014: 12.3.7.2).
      *> The control: a function-specifier names its own function and a
      *> program-specifier its own program, and both are ignored.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7948F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE "FUNC" TO R
           GOBACK.
       END FUNCTION PB7948F.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7948G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7948G.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE "OWN " TO R
           GOBACK.
       END FUNCTION PB7948G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7948P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7948P
           FUNCTION PB7948G
           FUNCTION PB7948O AS "PB7948F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 V PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION PB7948G TO W.
           MOVE FUNCTION PB7948O TO V.
           DISPLAY W V.
           STOP RUN.
       END PROGRAM PB7948P.
