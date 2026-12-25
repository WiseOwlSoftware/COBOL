      *>--- conformance-case
      *> id: s14-bit-use-float
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: s14-bit-using-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR6: the operands of the position are
      *> fixed-point literals; the marked line writes a floating-point one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITUSEFLOAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITUSEFLOATS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL PN USING BT (2)
<<         CALL PN USING B (0.9E1:8)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITUSEFLOATS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITUSEFLOATS.
       END PROGRAM S14BITUSEFLOAT.
