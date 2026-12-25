      *>--- conformance-case
      *> id: function-bit-argument-subscripted-by-data-name-control
      *> rules: [2002-SR-8.4.2.2.2-12, 2014-SR-8.4.2.2.2-14,
      *>    SR-8.4.3.2.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> function-bit-argument-subscripted-by-data-name:
      *> the same program with the violation removed. The control of
      *> function-bit-argument-subscripted-by-a-floating-point-literal
      *> as well.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BITF1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 1(8) USAGE BIT.
       01 L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION BITF1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITM1-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BITF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 BG.
          05 B8 PIC 1(8) USAGE BIT OCCURS 2 VALUE B"11110000".
       01 WR PIC X(8).
       PROCEDURE DIVISION.
           MOVE FUNCTION BITF1(B8(1)) TO WR
           DISPLAY WR
           STOP RUN.
       END PROGRAM BITM1-C.
