      *>--- conformance-case
      *> id: call-bit-subscript-expression-with-a-data-item
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6, SR-14.9.4.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-bit-using-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR6 (§2002:14.8.4.2 SR6, in other words
      *> §2023:14.9.4.3 SR6):
      *> a subscript of a bit data item passed by reference is a literal
      *> or one of the "arithmetic expressions in which all operands are
      *> fixed-point numeric literals". The second operand of the
      *> marked expression is a data item. A compiler that refuses only
      *> a data item that stands alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITSUBEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITSUBEXPRS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL PN USING BT (2)
<<         CALL PN USING BT (1 + I)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITSUBEXPRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITSUBEXPRS.
       END PROGRAM S14BITSUBEXPR.
