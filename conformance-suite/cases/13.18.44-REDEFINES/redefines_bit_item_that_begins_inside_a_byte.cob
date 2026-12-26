      *>--- conformance-case
      *> id: redefines_bit_item_that_begins_inside_a_byte
      *> rules: [GR-13.18.44.4-1, 2014-GR-13.18.44.3-1,
      *>    2002-GR-13.16.42.3-1, 2014-SR-13.18.44.2-15,
      *>    SR-13.18.44.3-15]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.4 GR1: "Storage association for the subject of
      *> the entry starts at the first bit of the data item referenced
      *> by data-name-2" (§2014:13.18.44.3 GR1, §2002:13.16.42.3 GR1).
      *> B2 is the second item of four bits of G and shares a byte with
      *> B1; B2R redefines it. BR redefines B of H, whose five bits
      *> follow three. A value moved by one name is read by the other,
      *> and the bits before the item are unchanged. Fails if a
      *> redefinition starts at the byte that holds the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M10RBIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  B1 PIC 1(4) USAGE BIT.
           05  B2 PIC 1(4) USAGE BIT.
           05  B2R REDEFINES B2 PIC 1(4) USAGE BIT.
       01  H.
           05  A PIC 1(3) USAGE BIT.
           05  B PIC 1(5) USAGE BIT.
           05  BR REDEFINES B PIC 1(5) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE B"0000" TO B1
           MOVE B"0110" TO B2
           IF B2R = B"0110" AND B1 = B"0000"
               DISPLAY "B2R READS B2"
           ELSE
               DISPLAY "B2R READS OTHER BITS"
           END-IF
           MOVE B"1001" TO B2R
           IF B2 = B"1001" AND B1 = B"0000"
               DISPLAY "B2 READS B2R"
           ELSE
               DISPLAY "B2 READS OTHER BITS"
           END-IF
           MOVE B"000" TO A
           MOVE B"00000" TO B
           MOVE B"11010" TO BR
           IF A = B"000" AND B = B"11010"
               DISPLAY "B READS BR"
           ELSE
               DISPLAY "B READS OTHER BITS"
           END-IF
           STOP RUN.
