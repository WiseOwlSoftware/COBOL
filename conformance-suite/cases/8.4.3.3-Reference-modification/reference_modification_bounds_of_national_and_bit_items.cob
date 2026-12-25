      *>--- conformance-case
      *> id: reference_modification_bounds_of_national_and_bit_items
      *> rules: [GR-8.4.3.3.4-5, 2014-GR-8.4.2.3.3-5,
      *>    2002-GR-8.4.2.3.3-5]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.3.4 GR5 (§2014:8.4.2.3.3 GR5, §2002:8.4.2.3.3 GR5):
      *> "If the usage of identifier-1 is bit, positions used in
      *> evaluation are bit positions; otherwise, positions used in
      *> evaluation are character positions." The leftmost position, and
      *> the sum of it and the length minus the value one, shall be
      *> "less than or equal to the number of positions in the data item
      *> referenced by identifier-1"; beyond that "the EC-BOUND-REF-MOD
      *> exception condition is set to exist". N has 5 positions, B has
      *> 10. For each: the last position, the one after it, a length
      *> that ends at the last position, and a length that ends one
      *> after it. A MOVE to RN or RB fills the second position with a
      *> space or a zero.
      *> Fails if the bound is the size in bytes: N would admit position
      *> 6, and B would refuse position 10.
        >>TURN EC-BOUND-REF-MOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RMBNDNB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N(5) USAGE NATIONAL VALUE N"ABCDE".
       01 B PIC 1(10) USAGE BIT VALUE B"1010110011".
       01 I PIC 99.
       01 RN PIC N(2) USAGE NATIONAL.
       01 RB PIC 1(2) USAGE BIT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-BOUND-REF-MOD.
       H-P.
           DISPLAY "EC-BOUND-REF-MOD".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE 5 TO I.
           MOVE N (I:1) TO RN.
           IF RN = N"E " DISPLAY "N POSITION 5"
               ELSE DISPLAY "N POSITION 5 WRONG" END-IF.
           MOVE 6 TO I.
           MOVE N (I:1) TO RN.
           DISPLAY "N POSITION 6".
           MOVE 2 TO I.
           MOVE N (4:I) TO RN.
           IF RN = N"DE" DISPLAY "N LENGTH 2"
               ELSE DISPLAY "N LENGTH 2 WRONG" END-IF.
           MOVE 3 TO I.
           MOVE N (4:I) TO RN.
           DISPLAY "N LENGTH 3".
           MOVE 10 TO I.
           MOVE B (I:1) TO RB.
           IF RB = B"10" DISPLAY "B POSITION 10"
               ELSE DISPLAY "B POSITION 10 WRONG" END-IF.
           MOVE 11 TO I.
           MOVE B (I:1) TO RB.
           DISPLAY "B POSITION 11".
           MOVE 2 TO I.
           MOVE B (9:I) TO RB.
           IF RB = B"11" DISPLAY "B LENGTH 2"
               ELSE DISPLAY "B LENGTH 2 WRONG" END-IF.
           MOVE 3 TO I.
           MOVE B (9:I) TO RB.
           DISPLAY "B LENGTH 3".
           STOP RUN.
