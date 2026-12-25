      *>--- conformance-case
      *> id: suite23_items_not_aligned_by_themselves
      *> rules: [GR-13.18.55.4-10, 2014-GR-13.18.55.3-9,
      *>    2002-GR-13.16.53.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.55.4 GR10: "An implementor may optionally specify
      *> automatic alignment for any internal data representations
      *> except for bit data items and, within a record, data items
      *> described with usage display or national." So no unused bytes
      *> or bits stand between such items, whatever the implementor
      *> does with the others: a group has the size of its items
      *> together.
      *> CHARS: one, four and three characters of usage display, the
      *> second numeric. NATIONAL: one and three national characters
      *> beside an item of four. BITS: three and two bits.
      *> Fails if an implementation puts filler before an item of
      *> usage display, national or bit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23NOAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  G1-A PIC X VALUE "A".
           05  G1-B PIC 9(4) VALUE 1234.
           05  G1-C PIC X(3) VALUE "XYZ".
       01  G2.
           05  G2-A PIC N.
           05  G2-B PIC N(3).
       01  N4 PIC N(4).
       01  G3 GROUP-USAGE IS BIT.
           05  G3-A PIC 1(3).
           05  G3-B PIC 1(2).
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH (G1) = 8
               DISPLAY "CHARS TOGETHER"
           ELSE
               DISPLAY "CHARS APART"
           END-IF.
           DISPLAY G1.
           IF FUNCTION BYTE-LENGTH (G2) = FUNCTION BYTE-LENGTH (N4)
               DISPLAY "NATIONAL TOGETHER"
           ELSE
               DISPLAY "NATIONAL APART"
           END-IF.
           IF FUNCTION LENGTH (G3) = 5
               DISPLAY "BITS TOGETHER"
           ELSE
               DISPLAY "BITS APART"
           END-IF.
           STOP RUN.
