      *>--- conformance-case
      *> id: national_items_between_alphanumeric_items
      *> rules: [GR-8.4.3.3.4-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.6.2: "Alignment of data items of usage national is
      *> at a natural national character boundary." The boundary is the
      *> implementor's and is not shown: no program can show it, and the
      *> row is ruled so. Each national item of the
      *> group begins after an odd number of alphanumeric characters.
      *> Wherever the boundary is, an item occupies its own characters
      *> (§2023:8.4.3.3.4 GR1: the leftmost position is a national one)
      *> and shares none with the item before it or after it: each item
      *> keeps its value when its neighbours change, and reference
      *> modification finds its three characters one after the other
      *> from that boundary on.
      *> Fails if a national item is placed over a part of a neighbour,
      *> or if its characters are not where its boundary is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8BNATB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A1 PIC X.
           05  N1 PIC N(3) USAGE NATIONAL.
           05  A2 PIC X(3).
           05  N2 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABC" TO N1
           MOVE N"DE" TO N2
           MOVE "Q" TO A1
           MOVE "XYZ" TO A2
           PERFORM SHOW-P
           DISPLAY A1 A2
           MOVE N"abc" TO N1
           MOVE N"de" TO N2
           DISPLAY A1 A2
           IF N1 = N"abc" AND N2 = N"de" DISPLAY "CHANGED"
           ELSE DISPLAY "NOT CHANGED" END-IF
           STOP RUN.
       SHOW-P.
           IF N1 = N"ABC" DISPLAY "N1 KEPT"
           ELSE DISPLAY "N1 LOST" END-IF
           IF N1 (1:1) = N"A" AND N1 (2:1) = N"B"
                   AND N1 (3:1) = N"C"
               DISPLAY "THREE CHARACTERS"
           ELSE DISPLAY "OTHER CHARACTERS" END-IF
           IF N2 = N"DE" DISPLAY "N2 KEPT"
           ELSE DISPLAY "N2 LOST" END-IF.
