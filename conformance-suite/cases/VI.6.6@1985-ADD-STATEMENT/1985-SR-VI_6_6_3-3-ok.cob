      *>--- conformance-case
      *> id: 1985-SR-VI_6_6_3-3-ok
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_6_3-3:
      *> the same program with the violation removed.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ADDCMP-C.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  A PIC 9(10) VALUE 1.
000700 01  B PIC V9(8) VALUE 0.
000800 01  C PIC 9(9) VALUE 1.
000900 PROCEDURE DIVISION.
001000 P1.
001100     ADD A TO B.
001200     STOP RUN.
