      *>--- conformance-case
      *> id: GR-14_6_2_3_2-L2_7
      *> rules: [GR-14.6.2.3.2-L2.7, GR-14.6.2.3.2-p3,
      *>    2014-GR-14.6.2.1.2.1-L2.6]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:14.6.2.3.2 GRL2.7 (§2014:14.6.2.1.2.1 GRL2.6): "The length
      *> of each dynamic-length elementary item that is specified without
      *> a VALUE clause is set to zero." Two items without the clause
      *> have the length zero when the program is activated first, and
      *> the one with it, between the two, has the length of its value.
      *> Fails if only the first item is set, or if the item with a value
      *> is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNINIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-ITEM PIC X DYNAMIC LENGTH.
       01  V-ITEM PIC X DYNAMIC LENGTH VALUE "abc".
       01  D-ITEM-2 PIC N DYNAMIC LENGTH.
       01  L-NUM  PIC 9(4).
       01  L-NUM-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(D-ITEM) TO L-NUM
           MOVE L-NUM TO L-NUM-E
           DISPLAY "LEN=" L-NUM-E
           IF FUNCTION LENGTH(D-ITEM) = 0
               DISPLAY "INITIAL LENGTH ZERO"
           ELSE
               DISPLAY "INITIAL LENGTH NOT ZERO"
           END-IF
           DISPLAY "[" D-ITEM "]"
           IF FUNCTION LENGTH(D-ITEM-2) = 0
               DISPLAY "SECOND ITEM LENGTH ZERO"
           ELSE
               DISPLAY "SECOND ITEM LENGTH NOT ZERO"
           END-IF
           DISPLAY "[" V-ITEM "]"
           STOP RUN.
