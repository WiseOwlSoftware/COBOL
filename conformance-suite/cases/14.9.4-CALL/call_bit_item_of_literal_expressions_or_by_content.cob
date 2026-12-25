      *>--- conformance-case
      *> id: call_bit_item_of_literal_expressions_or_by_content
      *> rules: [2002-SR-14.8.4.2-6, 2014-SR-14.9.4.2-6,
      *>    SR-14.9.4.3-6, 2002-SR-14.8.4.2-8, 2014-SR-14.9.4.2-8,
      *>    SR-14.9.4.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR6 and SR8 (§2014:14.9.4.2 SR6 and SR8,
      *> §2002:14.8.4.2 SR6 and SR8): the subscript and the leftmost
      *> position of a bit item that is passed BY REFERENCE or returned
      *> into may be "arithmetic expressions whose result is a positive
      *> integer, in which all operands are numeric literals and in
      *> which the exponentiation operator is not specified". Calls 1
      *> to 5 write such expressions: 4 / 2 and 1.5 + 0.5 are 2, 6 / 2
      *> is 3, 3 - 2 is 1. SR6 asks it only "If the BY REFERENCE phrase
      *> is specified or implied", so the subscript and the leftmost
      *> position of an item passed BY CONTENT may be data items (calls
      *> 6 and 7). The part W (3 - 2:4 * 2) is the whole of W; the
      *> calls of a part (4 and 7) show that the statement is accepted.
      *> Fails if only a single literal is taken, or if SR6 is applied
      *> to BY CONTENT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I PIC 9 VALUE 4.
       01 J PIC 9 VALUE 1.
       01 PN PIC X(8) VALUE "P3BLEN".
       01 U.
          05 V PIC 1(8) USAGE BIT OCCURS 4 VALUE B"11110000".
       01 W PIC 1(8) USAGE BIT VALUE B"11110000".
       01 X PIC 1(8) USAGE BIT VALUE B"11110000".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "P3BLES" USING V (4 / 2)
           CALL "P3BLES" USING BY REFERENCE V (1.5 + 0.5)
           CALL "P3BLER" RETURNING V (6 / 2)
           CALL PN USING W (3 - 2:4 * 2)
           CALL "P3BLER" RETURNING X (3 - 2:4 * 2)
           CALL "P3BLES" USING BY CONTENT V (I)
           CALL PN USING BY CONTENT X (J:8)
           IF V (1) = B"11110000" DISPLAY "FIRST KEPT" END-IF
           IF V (2) = B"00001111" DISPLAY "SECOND CHANGED" END-IF
           IF V (3) = B"10100101" DISPLAY "THIRD RETURNED" END-IF
           IF V (4) = B"11110000" DISPLAY "FOURTH KEPT" END-IF
           IF X = B"10100101" DISPLAY "X RETURNED" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BLES.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           IF L = B"11110000" DISPLAY "UPPER" END-IF
           IF L = B"00001111" DISPLAY "LOWER" END-IF
           MOVE B"00001111" TO L
           GOBACK.
       END PROGRAM P3BLES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION RETURNING L.
       P1.
           MOVE B"10100101" TO L
           GOBACK.
       END PROGRAM P3BLER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P3BLEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "PART TAKEN"
           GOBACK.
       END PROGRAM P3BLEN.
       END PROGRAM P3BLE.
