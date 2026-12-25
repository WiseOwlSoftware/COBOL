      *>--- conformance-case
      *> id: function-bit-argument-reference-modified-by-data-name
      *> rules: [2002-SR-8.4.2.2.2-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002]}
      *> control: function-bit-argument-reference-modified-by-data-name-control
      *>---
      *> §2002:8.4.2.2.2 SR12 a): "subscripting and reference
      *> modification in argument-1 consist of only fixed-point numeric
      *> literals or arithmetic expressions in which all operands are
      *> fixed-point numeric literals and the exponentiation operator is
      *> not specified". The marked line modifies the argument by a
      *> data-name.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BITFB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 1(8) USAGE BIT.
       01 L-R PIC X(8).
       PROCEDURE DIVISION USING L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION BITFB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BITFB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 B16 PIC 1(16) USAGE BIT VALUE B"1111000011110000".
       01 BG.
          05 B8 PIC 1(8) USAGE BIT OCCURS 2 VALUE B"11110000".
       01 WR PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE FUNCTION BITFB(B16(I:8)) TO WR.
           DISPLAY WR.
           STOP RUN.
       END PROGRAM BITMB.
