      *>--- conformance-case
      *> id: call-nested-returning-bit-variable-subscript-ok
      *> rules: [2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8,
      *>    SR-14.9.4.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of call-nested-returning-bit-variable-subscript:
      *> the subscript is 1 + 1, an expression of literals whose result
      *> is the positive integer 2 (§2023:14.9.4.3 SR8). The called
      *> program moves B"10100101" to its item, and the second element
      *> of the table, and no other, shows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NRBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 2.
       01 T.
          05 BT PIC 1(8) USAGE BIT OCCURS 3 VALUE B"11110000".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "P3NRBCS" AS NESTED RETURNING BT (1 + 1)
           IF BT (1) = B"11110000" AND BT (3) = B"11110000"
               DISPLAY "FIRST AND THIRD KEPT" END-IF
           IF BT (2) = B"10100101" DISPLAY "SECOND CHANGED" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3NRBCS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10100101" TO L
           GOBACK.
       END PROGRAM P3NRBCS.
       END PROGRAM P3NRBC.
