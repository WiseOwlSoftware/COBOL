      *>--- conformance-case
      *> id: suite14-returning-group-and-numeric
      *> rules: [SR-14.8.3.2-p1, 2014-SR-14.8.2.1-p1,
      *>    2002-SR-14.7.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_returning_group_and_elementary
      *> source-format: fixed
      *>---
      *> §2014:14.8.2.1 p1: "the corresponding returning item shall be
      *> an alphanumeric group item or an elementary item of category
      *> alphanumeric, and the receiving operand shall be of the same
      *> length as the sending operand"
      *> The returning item is a group of four bytes, and the item that
      *> receives it is an elementary item of the same length but of
      *> category numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1IPB6HU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4).
       01 V PIC X VALUE "V".
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "W1IPB6HUN" AS NESTED RETURNING W
           DISPLAY V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1IPB6HUN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC XX.
          05 L2 PIC 99.
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE "00" TO L1
           MOVE 12 TO L2
           GOBACK.
       END PROGRAM W1IPB6HUN.
       END PROGRAM W1IPB6HU.
