      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14-key-control
      *> rules: [2002-SR-14.8.36.2-14]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:14.8.36.2 SR14: the control of the pointer and object key
      *> refusals. The same STRONG typed table sorted on its numeric key K
      *> is legal; K holds 3, 1, 2 by occurrence, so ascending order is 123.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6S14K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 ELEM OCCURS 3 TIMES.
             10 P USAGE POINTER.
             10 K PIC 9.
       01 TBL TYPE TT.
       01 R.
          05 R-K PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
           MOVE 3 TO K (1) MOVE 1 TO K (2) MOVE 2 TO K (3)
           SORT ELEM ON ASCENDING KEY K.
           MOVE K (1) TO R-K (1) MOVE K (2) TO R-K (2)
           MOVE K (3) TO R-K (3)
           DISPLAY R.
           STOP RUN.
