      *>--- conformance-case
      *> id: pb5577-destination-contained-hidden
      *> rules: [GR-13.18.18.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The container's A names its own GLOBAL B in its DESTINATION
      *> clause; the contained program validates R but declares a B of
      *> its own, which hides the container's B there (ISO §2023:8.4.6.2.1
      *> GR3a). Resolving the clause in the container's scope from the
      *> contained program is not built, so the operand is refused by
      *> name (COBOL7363) rather than moved to the contained program's B
      *> (kb/Work PB5577/2026-12-05-finisher-review-r1.md).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577HO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R GLOBAL.
          05 A PIC 9 DESTINATION B.
       01 B PIC 9 VALUE 0 GLOBAL.
       PROCEDURE DIVISION.
           CALL "PB5577HI"
           DISPLAY "OUTER B=" B
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577HI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           MOVE 7 TO A
           VALIDATE R
           DISPLAY "INNER B=" B
           GOBACK.
       END PROGRAM PB5577HI.
       END PROGRAM PB5577HO.
