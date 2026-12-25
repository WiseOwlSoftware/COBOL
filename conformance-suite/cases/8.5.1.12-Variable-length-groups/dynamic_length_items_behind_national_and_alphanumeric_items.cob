      *>--- conformance-case
      *> id: dynamic_length_items_behind_national_and_alphanumeric_items
      *> rules: [GR-8.5.1.12.2-p1, 2014-GR-8.5.1.9.1-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.12.2 p1 (§2014:8.5.1.9.1): "Two dynamic-length
      *> elementary items correspond if they start at the same relative
      *> byte positions within their groups."
      *> D1 stands behind two national characters. NB is their number of
      *> bytes, whatever a national character has (the compiler gives it,
      *> §2023:13.10.4 GR5, §2014:13.10.3 GR5), and D2 stands behind NB
      *> alphanumeric characters. So the two start at one byte position,
      *> the groups are compatible and the MOVE is legal. What it leaves
      *> in the positions of A2 depends on the national characters and is
      *> not shown.
      *> Fails if positions are counted in characters: 2 against NB, where
      *> a national character has more than one byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATPOS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NW PIC N(2).
       01  NB CONSTANT AS BYTE-LENGTH OF NW.
       01  G1.
           05  H1 PIC X(3) VALUE "abc".
           05  A1 PIC N(2) VALUE N"ab".
           05  D1 PIC X DYNAMIC LENGTH.
           05  Z1 PIC X VALUE "z".
       01  G2.
           05  H2 PIC X(3) VALUE "---".
           05  A2 PIC X(NB).
           05  D2 PIC X DYNAMIC LENGTH.
           05  Z2 PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "xyz" TO D1
           MOVE G1 TO G2
           DISPLAY "[" H2 "]"
           STOP RUN.
