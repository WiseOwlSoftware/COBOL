      *>--- conformance-case
      *> id: invoke-bit-item-subscript-not-an-integer
      *> rules: [SR-14.9.23.3-12]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: invoke-bit-item-subscript-exponentiation-control
      *>---
      *> §2023:14.9.23.3 SR12: the subscripts of a bit data item
      *> consist of "fixed-point numeric literals or arithmetic
      *> expressions whose result is a positive integer". The result of
      *> 3 / 2 is positive and no integer.
      *> Fails if only a result below 1 is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVBFRA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N PIC 9(4) VALUE 1.
       01 L PIC 9 VALUE 1.
       01 BT.
          05 B9 PIC 1(8) USAGE BIT OCCURS 3.
       01 BG.
          05 B8 PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF U NOT = NULL
<<             INVOKE U "M" USING B9(3 / 2)
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
