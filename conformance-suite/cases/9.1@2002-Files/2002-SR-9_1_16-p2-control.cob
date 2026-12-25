      *>--- conformance-case
      *> id: 2002-SR-9_1_16-p2-control
      *> rules: [2002-SR-9.1.16-p2, 2014-SR-9.1.16-p2, SR-9.1.19-p2,
      *>    1985-SR-XI.3.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-9_1_16-p2:
      *> the same program without the violation.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SORTREFK.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SORT-FILE ASSIGN TO "SORTWK".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 SD  SORT-FILE.
001000 01  SORT-REC PIC X(10).
001100 PROCEDURE DIVISION.
       MAIN-PARA.
001200     DISPLAY "CONTROL".
001300     STOP RUN.
