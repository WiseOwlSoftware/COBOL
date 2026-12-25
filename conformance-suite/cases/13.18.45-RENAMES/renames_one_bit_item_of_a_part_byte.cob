      *>--- conformance-case
      *> id: renames_one_bit_item_of_a_part_byte
      *> rules: [SR-13.18.45.3-10, 2014-SR-13.18.45.2-10,
      *>    2002-SR-13.16.43.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.45.3 SR10, §2014:13.18.45.2 SR10,
      *> §2002:13.16.43.2 SR9: "The area described by data-name-2
      *> THROUGH data-name-3 shall define an integral number of
      *> bytes." X1 renames one item without the THROUGH phrase, so
      *> its three bits are legal; X1 has the attributes and the
      *> storage of A. Fails if every RENAMES entry must fill whole
      *> bytes, or if X1 reaches the bits of B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REN1BIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  A PIC 1(3) USAGE BIT VALUE B"101".
           05  B PIC 1(5) USAGE BIT VALUE B"11011".
       66  X1 RENAMES A.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X1 = B"101" DISPLAY "X1 IS 101"
           ELSE DISPLAY "X1 IS NOT 101" END-IF
           MOVE B"010" TO X1
           IF A = B"010" DISPLAY "A IS 010"
           ELSE DISPLAY "A IS NOT 010" END-IF
           IF B = B"11011" DISPLAY "B IS 11011"
           ELSE DISPLAY "B IS NOT 11011" END-IF
           STOP RUN.
