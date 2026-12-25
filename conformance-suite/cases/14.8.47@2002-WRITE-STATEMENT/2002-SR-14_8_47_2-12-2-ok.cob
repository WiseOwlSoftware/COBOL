      *>--- conformance-case
      *> id: 2002-SR-14_8_47_2-12-2-ok
      *> rules: [2002-SR-13.3.5.2-4, 2002-SR-14.8.47.2-12,
      *>    2014-SR-13.4.5.2-4, SR-13.4.6.3-4, 2014-SR-14.9.47.2-12,
      *>    2014-SR-9.1.16-p2, 2014-SR-9.1.17-p2,
      *>    1985-SR-XI.3.2.3-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-14_8_47_2-12-2:
      *> the same program with the violation removed.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. WRSD-C.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT SFILE ASSIGN TO "SORTWK".
000700 DATA DIVISION.
000800 FILE SECTION.
000900 SD  SFILE.
001000 01  SREC PIC X(10).
001100 PROCEDURE DIVISION.
001200 MAIN-PARA.
001300     CONTINUE.
001400     STOP RUN.
