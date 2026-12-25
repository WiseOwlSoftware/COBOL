      *>--- conformance-case
      *> id: call-bit-position-expression-with-a-data-item
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6, SR-14.9.4.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-bit-using-ok
      *> source-format: fixed
      *>---
      *> §2014:14.9.4.2 SR6 (§2002:14.8.4.2 SR6, in other words
      *> §2023:14.9.4.3 SR6):
      *> a leftmost position of a bit data item passed by reference is a
      *> literal or one of the "arithmetic expressions in which all
      *> operands are fixed-point numeric literals". The first operand
      *> of the marked expression is a data item; its value, 1, is on
      *> a byte boundary. A compiler that refuses only a data item that
      *> stands alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITPOSEXPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITPOSEXPRS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL PN USING BT (2)
<<         CALL PN USING B (J - 8:8)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITPOSEXPRS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITPOSEXPRS.
       END PROGRAM S14BITPOSEXPR.
