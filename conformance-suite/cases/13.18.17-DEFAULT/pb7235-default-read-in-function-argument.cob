      *>--- conformance-case
      *> id: pb7235-default-read-in-function-argument
      *> rules: [GR-13.18.17.4-1, GR-14.9.50.4-6]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1: where stage one establishes a default
      *> for an item invalid on format, "any subsequent reference to that
      *> data item during the execution of the current VALIDATE statement
      *> uses the default value". The argument of a user-defined function
      *> a condition activates is such a reference: the function receives
      *> the default. S is "x", invalid on format, and its default is 3,
      *> so TWICE(S) is 6: F (INVALID WHEN TWICE(S) = 6) is invalid and
      *> G (INVALID WHEN TWICE(S) = 0) is valid.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A          PIC 9.
       01  R          PIC 99.
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           COMPUTE R = A * 2
           GOBACK.
       END FUNCTION TWICE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ST-F       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR F.
       01  ST-G       PIC 9 VALIDATE-STATUS IS 1 WHEN ERROR FOR G.
       01  REC.
           05  S      PIC 9 DEFAULT 3.
           05  F      PIC X INVALID WHEN FUNCTION TWICE(S) = 6.
           05  G      PIC X INVALID WHEN FUNCTION TWICE(S) = 0.
       01  ST-F-E PIC X.
       01  ST-G-E PIC X.
       PROCEDURE DIVISION.
           MOVE "xfg" TO REC
           MOVE 0 TO ST-F ST-G
           VALIDATE REC
           MOVE ST-F TO ST-F-E
           MOVE ST-G TO ST-G-E
           DISPLAY "ST-F=" ST-F-E " ST-G=" ST-G-E
           STOP RUN.
       END PROGRAM PDF.
