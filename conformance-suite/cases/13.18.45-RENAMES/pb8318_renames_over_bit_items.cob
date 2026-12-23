      *>--- conformance-case
      *> id: pb8318_renames_over_bit_items
      *> rules: [SR-13.18.45.3-10, GR-13.18.45.4-2, GR-8.5.1.6.3-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the bits of a character are those of ASCII here, and
      *> the device form of a boolean item in DISPLAY is the implementor's
      *> (§2023:14.9.11.4 GR1).
      *>
      *> kb/Work PB8318: a RENAMES THROUGH over bit items that begin inside
      *> a byte. 13.18.45.3 SR10 asks for an area of whole bytes, and
      *> 13.18.45.4 GR2 makes the entry a group of all the items in it.
      *> 8.5.1.6.3: a bit item takes the next bit position, and filler
      *> completes the last byte before an item that is no bit item.
      *>
      *> R1: A 4 bits, B 8 bits across a byte boundary, 4 bits of filler, D:
      *>     3 bytes. "A" is 01000001 and "B" 01000010, so A is 0100 and
      *>     B 0001 0100. "x" is 01111000, "y" 01111001: 0111, 1000 0111.
      *> R2: P, a bit group of 3 + 2 * 2 + 3 = 10 bits 3 times, 2 bits of
      *>     filler, Z: 6 bytes. "uvwx" is 01110101 01110110 01110111
      *>     01111000, so G (3), the bits 21 to 30, is 0111 0111 10.
      *> R3: A 4 bits, B 8 bits 3 times, 4 bits of filler, D: 5 bytes.
      *> R4: H is ALIGNED, so each occurrence of its 3 bits begins a byte
      *>     and 5 bits of filler follow the first; K follows the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8318RN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
          05 A PIC 1(4) USAGE BIT.
          05 B PIC 1(8) USAGE BIT.
          05 D PIC X.
          66 RA RENAMES A THRU D.
       01 R2.
          05 P PIC X.
          05 G GROUP-USAGE BIT OCCURS 3.
             10 GA PIC 1(3) USAGE BIT.
             10 GB PIC 1(2) USAGE BIT OCCURS 2.
             10 GC PIC 1(3) USAGE BIT.
          05 Z PIC X.
          66 TA RENAMES P THRU Z.
       01 R3.
          05 A3 PIC 1(4) USAGE BIT.
          05 B3 PIC 1(8) USAGE BIT OCCURS 3.
          05 D3 PIC X.
          66 RB RENAMES A3 THRU D3.
       01 R4.
          05 E PIC X.
          05 H PIC 1(3) USAGE BIT ALIGNED OCCURS 2.
          05 K PIC 1(4) USAGE BIT.
          05 L PIC X.
          66 RC RENAMES E THRU L.
       01 LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO R1.
           DISPLAY "1 [" RA "] " A " " B " " D.
           MOVE "xyz" TO RA.
           DISPLAY "2 [" R1 "] " A " " B " " D.
           MOVE "ABCDEF" TO R2.
           DISPLAY "3 [" TA "] " P " " Z.
           MOVE "tuvwxy" TO TA.
           DISPLAY "4 [" R2 "] " GA (3) " " GB (3 1) " " GB (3 2) " "
               GC (3) " " Z.
           MOVE "ABCDE" TO R3.
           DISPLAY "5 [" RB "] " A3 " " B3 (1) " " B3 (3) " " D3.
           MOVE "vwxyz" TO RB.
           DISPLAY "6 [" R3 "] " A3 " " B3 (1) " " B3 (3) " " D3.
           MOVE "EABF" TO R4.
           DISPLAY "7 [" RC "] " E " " L.
           MOVE "wxyz" TO RC.
           DISPLAY "8 [" R4 "] " H (1) " " H (2) " " K " " L.
           COMPUTE LEN = FUNCTION LENGTH (RA). DISPLAY "9 " LEN.
           COMPUTE LEN = FUNCTION LENGTH (TA). DISPLAY "10 " LEN.
           COMPUTE LEN = FUNCTION LENGTH (RB). DISPLAY "11 " LEN.
           COMPUTE LEN = FUNCTION LENGTH (RC). DISPLAY "12 " LEN.
           MOVE "ABC" TO R1.
           IF RA = "ABC" DISPLAY "13 EQUAL" ELSE DISPLAY "13 NOT".
           STOP RUN.
