      *>--- conformance-case
      *> id: call-returning-bit-subscript-expression-with-a-data-item
      *> rules: [2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8, SR-14.9.4.3-8]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-bit-returning-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR8: a subscript of identifier-3, a bit data
      *> item, is a literal or an arithmetic expression "in which all
      *> operands are numeric literals" (§2014:14.9.4.2 SR8 and
      *> §2002:14.8.4.2 SR8 in other words). The second operand of the
      *> marked expression is a data item. A compiler that refuses
      *> only a data item that stands alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETSUBEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITRETSUBEXPRS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14BITRETSUBEXPRS" RETURNING BT (2)
<<         CALL "S14BITRETSUBEXPRS" RETURNING BT (1 + I)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETSUBEXPRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10100101" TO L
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITRETSUBEXPRS.
       END PROGRAM S14BITRETSUBEXPR.
