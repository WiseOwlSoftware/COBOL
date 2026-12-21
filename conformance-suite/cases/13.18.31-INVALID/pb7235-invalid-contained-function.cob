      *>--- conformance-case
      *> id: pb7235-invalid-contained-function
      *> rules: [GR-13.18.31.4-3, GR-13.18.27.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes an INVALID clause whose
      *> condition activates a user-defined function at each use.
      *> The container binds its GLOBAL entries' conditions in its own
      *> scope for the programs it contains, but a staged function
      *> activation is its own; carrying it into the contained
      *> program's VALIDATE is not built, so the operand is refused by
      *> name (COBOL7363), never validated in part (kb/Work PB7235).
      *> A's condition activates an intrinsic function, which stages
      *> nothing, so it alone would be validated.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PB7235TR.
       DATA DIVISION.
       LINKAGE SECTION.
       01  TAG           PIC X.
       01  RES           PIC 9.
       PROCEDURE DIVISION USING TAG RETURNING RES.
           MOVE 1 TO RES
           GOBACK.
       END FUNCTION PB7235TR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235FO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PB7235TR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LIM PIC 99 VALUE 50.
       01 R GLOBAL.
          05 A PIC 99 INVALID WHEN FUNCTION INTEGER (LIM) < A.
          05 B PIC 9 INVALID WHEN FUNCTION PB7235TR ("B") = 0.
       PROCEDURE DIVISION.
           MOVE "701" TO R
           CALL "PB7235FI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7235FI.
       PROCEDURE DIVISION.
           VALIDATE R
           GOBACK.
       END PROGRAM PB7235FI.
       END PROGRAM PB7235FO.
