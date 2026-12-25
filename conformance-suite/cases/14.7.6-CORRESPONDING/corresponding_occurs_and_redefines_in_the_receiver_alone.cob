      *>--- conformance-case
      *> id: corresponding_occurs_and_redefines_in_the_receiver_alone
      *> rules: [1985-GR-VI.6.4.3-4, 2002-GR-14.6.5-4, 2002-GR-14.6.5-5,
      *>    2014-GR-14.7.5-4, 2014-GR-14.7.5-5, GR-14.7.6-4,
      *>    GR-14.7.6-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:14.7.6 4): "Neither data item contains an OCCURS,
      *> REDEFINES, or RENAMES clause"; 5): "Neither data item is
      *> subordinate to a group item that is subordinate to D1 or D2
      *> when the group item contains an OCCURS or REDEFINES clause."
      *> §1985:VI.6.4.3 GR4 ignores such an item "as well as those data
      *> items subordinate to the data item that contains the
      *> REDEFINES, OCCURS, or USAGE IS INDEX clause".
      *> SND has neither clause. In RCV the group G and the item T have
      *> OCCURS, the group R and the item V have REDEFINES, so only X
      *> corresponds: "-abcdef" becomes "1abcdef".
      *> Fails if the clauses are looked for on the sending side alone:
      *> then Y OF G (a or b), T (d or e), Z OF R (c) or V (f) changes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRCVA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SND.
          05 X PIC X VALUE "1".
          05 G.
             10 Y PIC X VALUE "2".
          05 R.
             10 Z PIC X VALUE "3".
          05 T PIC X VALUE "4".
          05 V PIC X VALUE "5".
       01 RCV.
          05 X PIC X.
          05 G OCCURS 2 TIMES.
             10 Y PIC X.
          05 W PIC X.
          05 R REDEFINES W.
             10 Z PIC X.
          05 T PIC X OCCURS 2 TIMES.
          05 U PIC X.
          05 V REDEFINES U PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "-abcdef" TO RCV
           MOVE CORRESPONDING SND TO RCV
           DISPLAY RCV
           STOP RUN.
