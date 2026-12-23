      *>--- conformance-case
      *> id: GR-14_6_5-p1-program
      *> rules: [GR-14.6.5-p1, GR-14.6.5-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.5 (GR-14.6.5-p1): "The result of the execution of
      *> a program, function, or method that specifies a RETURNING
      *> phrase in its ..."
      *> A called program's RETURNING item reaches the CALL
      *> statement's: another value or none prints otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP-F2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RES PIC 9(3) VALUE 0.
       01  RES-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP-F2" RETURNING RES
           MOVE RES TO RES-E
           DISPLAY RES-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-F2.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC 9(3).
       PROCEDURE DIVISION RETURNING RV.
           MOVE 42 TO RV
           GOBACK.
       END PROGRAM SUBP-F2.
       END PROGRAM MAINP-F2.
