      *>--- conformance-case
      *> id: group_of_one_dynamic_length_item
      *> rules: [GR-8.5.4-2, 2014-GR-8.5.4-2]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.4 and §2014:8.5.4: a zero-length item is, among
      *> others, "A group data item containing only a subordinate
      *> zero-length item." D is a dynamic-length elementary item, the
      *> only item of G. With no character in D the length of G is 0
      *> and DISPLAY shows nothing between the brackets; with two it
      *> is 2; emptied again, it is 0 again.
      *> Fails if the length of G is taken from occurs-depending
      *> tables only, or if D counts at least one character in it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ZLDYGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  D PIC X DYNAMIC LENGTH.
       01  L PIC 9(3).
       01  E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "" TO D
           PERFORM SHOW-P
           MOVE "AB" TO D
           PERFORM SHOW-P
           MOVE "" TO D
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           MOVE FUNCTION LENGTH (G) TO L
           MOVE L TO E
           DISPLAY E " [" G "]".
