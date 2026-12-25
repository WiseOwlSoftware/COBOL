      *>--- conformance-case
      *> id: s14-bit-returning-ok
      *> rules: [2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8, SR-14.9.4.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6 and SR8: a byte-aligned bit item with a
      *> literal subscript or leftmost position is a CALL operand.
      *> The control of the s14-bit-returning tests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRET.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PN PIC X(30) VALUE "S14BITRETS".
       01 I PIC 9 VALUE 2.
       01 J PIC 9 VALUE 9.
       01 K PIC 9 VALUE 8.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"10100101".
       01 B PIC 1(24) USAGE BIT VALUE B"101001011010010110100101".
       PROCEDURE DIVISION.
       MAIN.
           CALL "S14BITRETS" RETURNING BT (2)
           CALL "S14BITRETS" RETURNING B (9:8)
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14BITRETS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10100101" TO L
           DISPLAY "CALLED"
           GOBACK.
       END PROGRAM S14BITRETS.
       END PROGRAM S14BITRET.
