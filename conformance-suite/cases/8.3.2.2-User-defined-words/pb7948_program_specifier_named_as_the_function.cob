      *>--- conformance-case
      *> id: pb7948_program_specifier_named_as_the_function
      *> rules: [SR-8.3.2.2-p3, 2002-SR-8.3.1.1.1-p3,
      *>    2014-SR-8.3.1.1.1-p3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "which type a
      *>     word is used as is read in the text"}
      *> control: pb7948_specifier_of_the_same_kind_ignored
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
      *> A program-specifier declares the name of the function it
      *> stands in: the FUNCTION-ID paragraph (its sequence number area
      *> reads <<) and the specifier give one word two types.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7948E.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "external".
           GOBACK.
       END PROGRAM PB7948E.
       IDENTIFICATION DIVISION.
<<     FUNCTION-ID. PB7948B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7948B AS "PB7948E".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
       F-P.
           MOVE "FUNC" TO R
           GOBACK.
       END FUNCTION PB7948B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7948M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7948B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION PB7948B TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM PB7948M.
