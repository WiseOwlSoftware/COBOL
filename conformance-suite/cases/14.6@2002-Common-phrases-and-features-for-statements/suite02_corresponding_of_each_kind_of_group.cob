      *>--- conformance-case
      *> id: suite02_corresponding_of_each_kind_of_group
      *> rules: [2002-GR-14.6.5-p1, GR-14.7.6-p1, 2014-GR-14.7.5-p1,
      *>    2002-GR-14.8.24.3-6, 2014-GR-14.9.24.3-11, GR-14.9.25.4-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 p1: "D1 and D2 are identifiers that refer to
      *> alphanumeric group items, bit group items, national group
      *> items, or strongly-typed group items." The NOTE: "When D1 and
      *> D2 refer to national groups or bit groups, D1 and D2 are
      *> processed as group items and not as elementary items." In each
      *> pair FLD-A corresponds and the other two do not. An elementary
      *> move of the whole group would put the sender's FLD-C (in front
      *> of FLD-A) into the receiver's FLD-X: every receiver would then
      *> print another FLD-X, and another FLD-A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CORK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T-1 TYPEDEF STRONG.
          05 FLD-C PIC X(2).
          05 FLD-A PIC X(3).
       01 T-2 TYPEDEF STRONG.
          05 FLD-X PIC X(2).
          05 FLD-A PIC X(3).
       01 AN-1.
          05 FLD-C PIC X(2) VALUE "cc".
          05 FLD-A PIC X(3) VALUE "abc".
       01 AN-2.
          05 FLD-X PIC X(2) VALUE "xx".
          05 FLD-A PIC X(3) VALUE "---".
       01 BI-1 GROUP-USAGE BIT.
          05 FLD-C PIC 1(2) VALUE B"00".
          05 FLD-A PIC 1(3) VALUE B"101".
       01 BI-2 GROUP-USAGE BIT.
          05 FLD-X PIC 1(2) VALUE B"11".
          05 FLD-A PIC 1(3) VALUE B"010".
       01 NA-1 GROUP-USAGE NATIONAL.
          05 FLD-C PIC N(2) VALUE N"cc".
          05 FLD-A PIC N(3) VALUE N"abc".
       01 NA-2 GROUP-USAGE NATIONAL.
          05 FLD-X PIC N(2) VALUE N"xx".
          05 FLD-A PIC N(3) VALUE N"---".
       01 ST-1 TYPE T-1.
       01 ST-2 TYPE T-2.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CORRESPONDING AN-1 TO AN-2
           DISPLAY "ALPHANUMERIC " FLD-X OF AN-2 " " FLD-A OF AN-2
           MOVE CORRESPONDING BI-1 TO BI-2
           IF FLD-A OF BI-2 = B"101" DISPLAY "BIT A MOVED"
           ELSE DISPLAY "BIT A WRONG" END-IF
           IF FLD-X OF BI-2 = B"11" DISPLAY "BIT X KEPT"
           ELSE DISPLAY "BIT X WRONG" END-IF
           MOVE CORRESPONDING NA-1 TO NA-2
           IF FLD-A OF NA-2 = N"abc" DISPLAY "NATIONAL A MOVED"
           ELSE DISPLAY "NATIONAL A WRONG" END-IF
           IF FLD-X OF NA-2 = N"xx" DISPLAY "NATIONAL X KEPT"
           ELSE DISPLAY "NATIONAL X WRONG" END-IF
           MOVE "cc" TO FLD-C OF ST-1
           MOVE "abc" TO FLD-A OF ST-1
           MOVE "xx" TO FLD-X OF ST-2
           MOVE "---" TO FLD-A OF ST-2
           MOVE CORRESPONDING ST-1 TO ST-2
           DISPLAY "STRONG " FLD-X OF ST-2 " " FLD-A OF ST-2
           STOP RUN.
