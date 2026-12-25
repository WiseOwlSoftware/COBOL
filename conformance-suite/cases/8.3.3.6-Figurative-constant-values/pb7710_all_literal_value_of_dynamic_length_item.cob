      *>--- conformance-case
      *> id: pb7710_all_literal_value_of_dynamic_length_item
      *> rules: [GR-8.3.3.6.4-3, GR-13.18.19.4-1, 2014-GR-8.3.1.2.5.3-2,
      *>    2014-GR-8.6.3-p12, 2014-SR-13.16.2-18, SR-13.16.3-18,
      *>    2014-GR-13.18.19.3-1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> The VALUE of a dynamic-length elementary item given as ALL
      *> literal-1. The item has no number of character positions before
      *> its value is stored, so the figurative constant is not repeated
      *> to one: "The length of the string is the length of literal-1"
      *> (§2023:8.3.3.6.4 GR3 c; §2014:8.3.1.2.5.3 GR2 d the same).
      *> Each item is shown between brackets with its length.
      *> P: ALL "PQR" is PQR, 3. N: the national ALL N"PQ" is PQ, two
      *> positions (LENGTH of a dynamic-length item counts bytes,
      *> §2023:15.50.4 RV6).
      *> L: LIMIT 5 and ALL "AB": AB, 2, not cut or repeated to 5.
      *> G: a member of a group. T: each occurrence of a table.
      *> I: INITIALIZE ... TO VALUE stores the same value again.
      *> F: the control, a fixed-length PIC X(5), where the string is
      *> repeated to the size of the item (§2023:8.3.3.6.4 GR2): ABABA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7710DV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC X DYNAMIC LENGTH VALUE ALL "PQR".
       01  N PIC N DYNAMIC LENGTH VALUE ALL N"PQ".
       01  L PIC X DYNAMIC LENGTH LIMIT 5 VALUE ALL "AB".
       01  G.
           05  G1 PIC X(2) VALUE "GG".
           05  G2 PIC X DYNAMIC LENGTH VALUE ALL "XYZ".
       01  TB.
           05  TT OCCURS 2.
               10  T PIC X DYNAMIC LENGTH VALUE ALL "TU".
       01  F PIC X(5) VALUE ALL "AB".
       01  K PIC 99.
       01  K-X REDEFINES K PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (P) TO K
           DISPLAY "P [" P "] " K-X
           IF N = N"PQ" AND
               FUNCTION LENGTH (N) = FUNCTION BYTE-LENGTH (N"PQ")
               DISPLAY "N PQ" END-IF
           MOVE FUNCTION LENGTH (L) TO K
           DISPLAY "L [" L "] " K-X
           MOVE FUNCTION LENGTH (G2) TO K
           DISPLAY "G [" G2 "] " K-X
           MOVE FUNCTION LENGTH (T (2)) TO K
           DISPLAY "T [" T (1) "][" T (2) "] " K-X
           MOVE "CHANGED" TO P
           INITIALIZE P ALL TO VALUE
           MOVE FUNCTION LENGTH (P) TO K
           DISPLAY "I [" P "] " K-X
           DISPLAY "F [" F "]"
           STOP RUN.
