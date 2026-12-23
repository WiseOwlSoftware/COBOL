      *>--- conformance-case
      *> id: pb7920-stop-status-pointer-function
      *> rules: [SR-14.9.42.3-2, 2002-SR-14.8.38.2-2,
      *>    2014-SR-14.9.38.2-2]
      *> source-format: fixed
      *>---
      *> The refusal beside pb7920-stop-status-function. ISO
      *> §2023:14.9.42.3 SR2 asks "an integer data item or a data
      *> item with usage display or usage national"; the pointer a
      *> function returns is neither.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7920FS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A USAGE POINTER.
       01  R USAGE POINTER.
       PROCEDURE DIVISION USING BY VALUE A RETURNING R.
           SET R TO A
           GOBACK.
       END FUNCTION PB7920FS.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7920SP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7920FS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE POINTER.
       PROCEDURE DIVISION.
           STOP RUN WITH NORMAL STATUS FUNCTION PB7920FS(P).
       END PROGRAM PB7920SP.
