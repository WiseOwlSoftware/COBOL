      *>--- conformance-case
      *> id: function-bit-argument-subscripted-by-a-floating-point-literal
      *> rules: [2002-SR-8.4.2.2.2-12, 2014-SR-8.4.2.2.2-14]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: function-bit-argument-subscripted-by-data-name-control
      *>---
      *> §2002:8.4.2.2.2 SR12 a) (§2014:8.4.2.2.2 SR14 a)): the
      *> subscripts of a bit argument passed by reference "consist of only
      *> fixed-point numeric literals or arithmetic expressions in which
      *> all operands are fixed-point numeric literals". On the marked line
      *> one operand is a floating-point literal. The 2023 text asks for
      *> numeric literals of any form.
      *> Fails if every numeric literal is taken for a fixed-point one.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. BITF3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 1(8) USAGE BIT.
       01 L-R PIC X(8).
       PROCEDURE DIVISION USING BY REFERENCE L-X RETURNING L-R.
           MOVE L-X TO L-R
           GOBACK.
       END FUNCTION BITF3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BITM3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION BITF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 1.
       01 BG.
          05 B8 PIC 1(8) USAGE BIT OCCURS 2 VALUE B"11110000".
       01 WR PIC X(8).
       PROCEDURE DIVISION.
<<         MOVE FUNCTION BITF3(B8(1 + 1.0E0)) TO WR
           DISPLAY WR
           STOP RUN.
       END PROGRAM BITM3.
