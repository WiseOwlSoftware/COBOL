      *>--- conformance-case
      *> id: pb5577-destination-contained-function
      *> rules: [GR-13.18.18.4-6, GR-13.18.27.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The container's GLOBAL R writes a DESTINATION clause whose
      *> subscript evaluates a function at each use.
      *> The container binds the clause's operands in its own scope for
      *> the programs it contains, but a staged function evaluation is
      *> its own; carrying it into the contained program's VALIDATE is
      *> not built, so the operand is refused by name (COBOL7363), never
      *> distributed in part (decision: kb/Work
      *> PB5577/2026-12-05-finisher-review-r2.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577FO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION G-OUT(FUNCTION INTEGER(2)).
       01 G-T GLOBAL.
          05 G-OUT PIC 9 OCCURS 3.
       PROCEDURE DIVISION.
           MOVE ZEROS TO G-T
           CALL "PB5577FI"
           DISPLAY "OUTER " G-T
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577FI.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           GOBACK.
       END PROGRAM PB5577FI.
       END PROGRAM PB5577FO.
