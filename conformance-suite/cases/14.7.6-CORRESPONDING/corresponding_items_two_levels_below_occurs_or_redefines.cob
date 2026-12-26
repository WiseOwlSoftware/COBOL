      *>--- conformance-case
      *> id: corresponding_items_two_levels_below_occurs_or_redefines
      *> rules: [2002-GR-14.6.5-5, 2014-GR-14.7.5-5, GR-14.7.6-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.6.5 item 5 (§2014:14.7.5, §2023:14.7.6): "Neither data
      *> item is subordinate to a group item that is subordinate to D1
      *> or D2 when the group item contains an OCCURS or REDEFINES
      *> clause." Y is in H, which is in G; Z is in Q, which is in R.
      *> In D1 the group G has OCCURS and R has REDEFINES, H and Q have
      *> neither; D2 has the same names without the clauses. Y and Z
      *> are subordinate to G and R, so only X corresponds, whichever
      *> of the two is the sender: "-ab" becomes "1ab" and "-abc"
      *> becomes "1abc".
      *> Fails if only the group directly above an item is looked at:
      *> then Y (a) or Z (b, or c in D1) changes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CORRDEEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1.
           05  X PIC X.
           05  G OCCURS 2 TIMES.
               10  H.
                   15  Y PIC X.
           05  W PIC X.
           05  R REDEFINES W.
               10  Q.
                   15  Z PIC X.
       01  D2.
           05  X PIC X.
           05  G.
               10  H.
                   15  Y PIC X.
           05  R.
               10  Q.
                   15  Z PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "1234" TO D1
           MOVE "-ab" TO D2
           MOVE CORRESPONDING D1 TO D2
           DISPLAY "CLAUSES IN THE SENDER " D2
           MOVE "123" TO D2
           MOVE "-abc" TO D1
           MOVE CORRESPONDING D2 TO D1
           DISPLAY "CLAUSES IN THE RECEIVER " D1
           STOP RUN.
