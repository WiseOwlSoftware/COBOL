      *>--- conformance-case
      *> id: suite14_returning_group_and_elementary
      *> rules: [SR-14.8.3.2-p1, 2014-SR-14.8.2.1-p1,
      *>    2002-SR-14.7.2.1-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.8.2.1 p1: "the corresponding returning item shall be
      *> an alphanumeric group item or an elementary item of category
      *> alphanumeric, and the receiving operand shall be of the same
      *> length as the sending operand"
      *> A group returning item of four bytes is received by an
      *> elementary alphanumeric item of four, and an elementary one by
      *> a group of four.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85B2IE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       01 G.
          05 G1 PIC X.
          05 G2 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W85B2IEN" AS NESTED RETURNING W
           DISPLAY W
           CALL "W85B2IEM" AS NESTED RETURNING G
           DISPLAY G2
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85B2IEN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L.
          05 L1 PIC XX.
          05 L2 PIC 99.
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE "AB" TO L1
           MOVE 12 TO L2
           GOBACK.
       END PROGRAM W85B2IEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85B2IEM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 E PIC X(4).
       PROCEDURE DIVISION RETURNING E.
       MAIN-P.
           MOVE "WXYZ" TO E
           GOBACK.
       END PROGRAM W85B2IEM.
       END PROGRAM W85B2IE.
