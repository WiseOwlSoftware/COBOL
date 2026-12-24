      *>--- conformance-case
      *> id: pb8318_renames_over_bit_items_variable_length
      *> rules: [GR-13.18.45.4-2, GR-8.5.1.6.3-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: a variable-length group and a RENAMES entry over bit
      *> items were not run on another compiler.
      *>
      *> kb/Work PB8318: a RENAMES THROUGH whose first bytes are bit items,
      *> in a MOVE with a variable-length group.
      *>
      *> 13.18.45.4 GR2: the entry is a group of the items it renames. A is
      *> 4 bits and B 8 bits, two bytes with the filler of 8.5.1.6.3, so the
      *> entry is two bytes, a table of three and one byte: compatible with
      *> V (8.5.1.12), whose table has two occurrences. S has the same
      *> layout as a group of its own, and both give the same.
      *>
      *> 1, 2 the elements correspond, and the third is filled with space;
      *> 3, 4 the capacity of V becomes the 3 occurrences of the sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318RV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC 1(4) USAGE BIT.
          05 B PIC 1(8) USAGE BIT.
          05 T PIC X OCCURS 3.
          05 D PIC X.
          66 RA RENAMES A THRU D.
       01 S.
          05 S1 PIC 1(4) USAGE BIT.
          05 S2 PIC 1(8) USAGE BIT.
          05 S3 PIC X OCCURS 3.
          05 S4 PIC X.
       01 V.
          05 VP PIC XX.
          05 VT PIC X OCCURS DYNAMIC CAPACITY VC FROM 1 TO 6.
          05 VZ PIC X.
       01 N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET VC TO 2.
           MOVE "pq" TO VP. MOVE "1" TO VT (1). MOVE "2" TO VT (2).
           MOVE "z" TO VZ.
           MOVE ALL "-" TO R S.
           MOVE V TO RA. DISPLAY "1 [" R "]".
           MOVE V TO S. DISPLAY "2 [" S "]".
           MOVE "ABcdeF" TO R S.
           MOVE RA TO V. MOVE VC TO N.
           DISPLAY "3 " VP " " VT (1) VT (2) VT (3) " " VZ " " N.
           MOVE "??" TO VP. SET VC TO 1.
           MOVE S TO V. MOVE VC TO N.
           DISPLAY "4 " VP " " VT (1) VT (2) VT (3) " " VZ " " N.
           STOP RUN.
