      *>--- conformance-case
      *> id: write-from-user-numeric-function
      *> rules: [2002-SR-14.8.47.2-4, 2014-SR-14.9.47.2-4,
      *>    SR-14.9.51.3-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: write-from-user-numeric-function-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.2 SR4 (§2014:14.9.47.2 SR4, §2023:14.9.51.3 SR4):
      *> "If identifier-1 is a function-identifier, it shall reference
      *> an alphanumeric, or national function." A function-identifier
      *> names a user-defined function as well as an intrinsic one, and
      *> WUNF is a user-defined numeric function. Fails if only the
      *> intrinsic functions are checked.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. WUNF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RES PIC 9(3).
       PROCEDURE DIVISION RETURNING RES.
       F-P.
           MOVE 42 TO RES
           GOBACK.
       END FUNCTION WUNF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUNFM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION WUNF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wunfm.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(3).
       PROCEDURE DIVISION.
       M1.
           OPEN OUTPUT F.
<<         WRITE F-REC FROM WUNF.
           CLOSE F.
           OPEN INPUT F.
           READ F.
           DISPLAY F-REC.
           CLOSE F.
           STOP RUN.
       END PROGRAM WUNFM.
