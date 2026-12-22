      *>--- conformance-case
      *> id: pb7890_clause_names_take_implicit_qualifiers
      *> rules: [SR-8.4.2.2.1-5, 2002-SR-8.4.1.1-5,
      *>    2014-SR-8.4.1.1-5, GR-13.18.31.4-3]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7890.
      *> §2023:8.4.2.2.1 SR5 (the same words in §2002:8.4.1.1 SR5 and
      *> §2014:8.4.1.1 SR5): "The name is a data-name referenced in a
      *> data description entry clause whose subject is subordinate to
      *> the same group item as that data-name. In this case, the names
      *> of any group items superordinate to both the data-name and the
      *> subject of the data description entry clause are used as
      *> implicit qualifiers for the reference".
      *> KD is described in G1 and in G2; each INVALID clause and each
      *> DESTINATION clause names the one of its own group without a
      *> qualifier.
      *> DERIVATION: both groups are "A1". V of G1 is invalid when its
      *> KD is "A", V of G2 when its KD is "B": [E][ ]. D of each group
      *> receives the W of its own group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7890G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 GA.
             10 KD PIC X.
             10 V PIC 9 INVALID WHEN KD = "A".
             10 W PIC 9 DESTINATION D.
          05 D PIC 9 VALUE 0.
       01 G2.
          05 GA.
             10 KD PIC X.
             10 V PIC 9 INVALID WHEN KD = "B".
             10 W PIC 9 DESTINATION D.
          05 D PIC 9 VALUE 0.
       01 S1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF G1.
       01 S2 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR V OF G2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A17" TO GA OF G1
           MOVE "A18" TO GA OF G2
           VALIDATE GA OF G1 GA OF G2
           DISPLAY "[" S1 "][" S2 "]"
           DISPLAY D OF G1 D OF G2
           STOP RUN.
