      *>--- conformance-case
      *> id: implicit_qualifier_of_a_higher_group
      *> rules: [SR-8.4.2.2.1-5, 2014-SR-8.4.1.1-5, 2002-SR-8.4.1.1-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.2.1 SR5 (§2014:8.4.1.1 SR5, §2002:8.4.1.1 SR5):
      *> "the names of any group items superordinate to both the
      *> data-name and the subject of the data description entry clause
      *> are used as implicit qualifiers for the reference".
      *> The subject T1 is in the group S of G1, and CNT is not: the one
      *> group superordinate to both is G1, two levels above T1. So the
      *> CNT of T1 is CNT OF G1, 2, and that of T2 is CNT OF G2, 4.
      *> §2023:13.18.38.4 GR8: a sending group has the occurrences that
      *> the object of DEPENDING gives, so S OF G1 sends "AB" and S OF
      *> G2 "VWXY".
      *> Fails if only the immediate group of the subject qualifies the
      *> name: CNT is then ambiguous.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IQHIGHER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 CNT PIC 9.
          05 S.
             10 T1 PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 G2.
          05 CNT PIC 9.
          05 S.
             10 T2 PIC X OCCURS 1 TO 5 DEPENDING ON CNT.
       01 W PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO CNT OF G1 CNT OF G2
           MOVE "ABCDE" TO S OF G1
           MOVE "VWXYZ" TO S OF G2
           MOVE 2 TO CNT OF G1
           MOVE 4 TO CNT OF G2
           MOVE S OF G1 TO W
           DISPLAY "G1 [" W "]"
           MOVE S OF G2 TO W
           DISPLAY "G2 [" W "]"
           STOP RUN.
