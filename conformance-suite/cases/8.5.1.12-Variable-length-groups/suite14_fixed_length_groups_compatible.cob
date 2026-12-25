      *>--- conformance-case
      *> id: suite14_fixed_length_groups_compatible
      *> rules: [GR-8.5.1.12.1-p4, 2014-GR-8.5.1.9-p4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.9 p4: "Two fixed-length groups are always
      *> compatible, unless they are strongly typed and have different
      *> type definitions."
      *> The two groups have unlike items and unlike lengths, and may
      *> be moved and compared; the move is one of characters, the
      *> shorter sender extended with spaces. Two groups strongly
      *> typed with one type definition are compatible too. So are GA
      *> and GB, which have different type definitions and are not
      *> strongly typed. Fails if the exception is applied to every
      *> group with a TYPE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14FXGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 STR TYPEDEF STRONG.
          05 S-A PIC X(2).
          05 S-B PIC X(2).
       01 G1.
          05 A PIC X(2) VALUE "AB".
          05 B PIC 9(3) VALUE 123.
       01 G2.
          05 C PIC X(4).
          05 D PIC X OCCURS 3.
       01 S1 TYPE STR.
       01 S2 TYPE STR.
       01 WA TYPEDEF.
          05 WA1 PIC X(2).
          05 WA2 PIC X(2).
       01 WB TYPEDEF.
          05 WB1 PIC X(4).
       01 GA TYPE WA.
       01 GB TYPE WB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE G1 TO G2
           DISPLAY C " " D (1) " [" D (2) D (3) "]"
           IF G1 = G2 DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
           MOVE "PQ" TO S-A OF S1
           MOVE "RS" TO S-B OF S1
           MOVE S1 TO S2
           DISPLAY S-A OF S2 " " S-B OF S2
           MOVE "PQRS" TO GA
           MOVE GA TO GB
           DISPLAY WB1 OF GB
           STOP RUN.
