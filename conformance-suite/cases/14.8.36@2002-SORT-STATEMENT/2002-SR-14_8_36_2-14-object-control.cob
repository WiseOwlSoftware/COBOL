      *>--- conformance-case
      *> id: 2002-SR-14_8_36_2-14-object-control
      *> rules: [2002-SR-14.8.36.2-14, 2014-SR-14.9.36.2-14,
      *>    SR-14.9.40.3-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of 2002-SR-14_8_36_2-14-object: the key data item is
      *> not of class object.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6S14O.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT TYPEDEF STRONG.
          05 ELEM OCCURS 3 TIMES.
             10 P USAGE OBJECT REFERENCE.
             10 K PIC 9.
       01 TBL TYPE TT.
       PROCEDURE DIVISION.
           MOVE 3 TO K (1) MOVE 1 TO K (2) MOVE 2 TO K (3)
           SORT ELEM ON ASCENDING KEY K.
           DISPLAY "DONE".
           STOP RUN.
