      *>--- conformance-case
      *> id: call-using-bit-subscript-expression-zero
      *> rules: [SR-14.9.4.3-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: call-using-bit-subscript-expression-zero-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6, for a bit data item passed by reference:
      *> "subscripting and the leftmost position in a reference
      *> modification of identifier-2 consist of only fixed-point
      *> numeric literals or arithmetic expressions whose result is a
      *> positive integer". The result of the subscript on the marked
      *> line is the integer zero. Fails if the check asks only for an
      *> integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUBZM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "CUBZS" USING BT (3 - 3)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CUBZS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       S-P.
           MOVE B"11110000" TO L
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM CUBZS.
       END PROGRAM CUBZM.
