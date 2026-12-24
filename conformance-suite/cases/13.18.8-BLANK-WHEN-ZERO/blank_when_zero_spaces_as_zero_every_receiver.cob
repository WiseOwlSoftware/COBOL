*>--- conformance-case
*> id: blank_when_zero_spaces_as_zero_every_receiver
*> rules: [GR-13.18.8.4-3]
*> accept: {from: 2023}
*> requires: [A.3-15, A.3-22, A.3-23]
*> source-format: free
*> portable: unverified
*>---
      *> 13.18.8.4 GR3: an all-space sender described BLANK WHEN ZERO is zero when the object of the operation "is a
      *> numeric or numeric-edited data item". A (display) and C (national) go to packed, binary, float, national and
      *> edited receivers, each holding 9 before; an alphanumeric receiver gets the spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BWZRCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC ZZ9.99 BLANK WHEN ZERO.
       01 C PIC 9(3)V9 BLANK WHEN ZERO USAGE NATIONAL.
       01 K PIC 9(3)V99 PACKED-DECIMAL VALUE 9.
       01 B PIC S9(4) BINARY VALUE 9.
       01 F USAGE FLOAT-LONG VALUE 9.
       01 N PIC 9(3) USAGE NATIONAL VALUE 9.
       01 E PIC $$9.99.
       01 X PIC X(6) VALUE "QQQQQQ".
       PROCEDURE DIVISION.
           MOVE 9 TO E
           MOVE 0 TO A
           MOVE 0 TO C
           MOVE A TO K B F N E X
           PERFORM SHOW
           DISPLAY "[" X "]"
           MOVE 9 TO K B F N E
           MOVE C TO K B F N E
           PERFORM SHOW
           STOP RUN.
       SHOW.
           IF K = 0 AND B = 0 AND F = 0 AND N = 0
               DISPLAY "ZERO"
           ELSE
               DISPLAY "NOT ZERO"
           END-IF
           DISPLAY "[" E "]".
