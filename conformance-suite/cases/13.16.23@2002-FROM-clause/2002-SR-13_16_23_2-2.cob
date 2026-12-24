      *>--- conformance-case
      *> id: 2002-SR-13_16_23_2-2
      *> rules: [2002-SR-13.16.23.2-2]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:13.16.23.2 SR2: "The category of identifier-1 and
      *> literal-1 shall be a permissible category as a sending operand
      *> in a MOVE statement where the receiving operand has the same
      *> PICTURE clause as the subject of the entry." The legal side:
      *> an integer item is sent to a numeric screen item and an
      *> alphanumeric literal to an alphanumeric one, as MOVE allows.
      *> The test 2002-SR-13_16_23_2-2-2 holds the refusal.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. FROMCAT.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 WS-NUM      PIC 99    VALUE 7.
000600 01 WS-E        PIC ZZ9.
000700 01 WS-R2       PIC X(5).
000800 SCREEN SECTION.
000900 01 S-1.
001000    05 LINE 1 COLUMN 1 PIC 9(3) FROM WS-NUM.
001100    05 LINE 2 COLUMN 1 PIC X(5) FROM "ABC".
001200 PROCEDURE DIVISION.
001300 MAIN-PARA.
001400     MOVE WS-NUM TO WS-E
001500     MOVE "ABC" TO WS-R2
001600     DISPLAY "[" WS-E "]"
001700     DISPLAY "[" WS-R2 "]"
001800     STOP RUN.
