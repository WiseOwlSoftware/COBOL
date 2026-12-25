      *>--- conformance-case
      *> id: national_item_after_bits_is_aligned
      *> rules: [2002-GR-13.16.58.3-8, 2014-GR-13.18.60.3-8,
      *>     GR-13.18.60.4-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.4 GR8: "The implicit or explicit USAGE
      *> NATIONAL clause specifies that a national coded character set
      *> shall be used to represent a data item in the storage of the
      *> computer, and that the data item shall be aligned on a
      *> character boundary."
      *> DERIVATION. In GE the national item, with the clause, stands
      *> between two items of three bits, in GI one without the
      *> clause. Aligned, it begins after the first character position
      *> and ends at a character boundary, and the last three bits are
      *> in one more: each group is at least two bytes longer than its
      *> national item. The size of the item itself is the
      *> implementor's.
      *> Fails if a national item begins at the bit after the first
      *> three: six bits are then less than one byte, and the group is
      *> one byte longer than the item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATALIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GE.
           05  E1 PIC 1(3) USAGE BIT.
           05  NE PIC N USAGE NATIONAL.
           05  E2 PIC 1(3) USAGE BIT.
       01  GI.
           05  I1 PIC 1(3) USAGE BIT.
           05  NI PIC N.
           05  I2 PIC 1(3) USAGE BIT.
       01  D PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE D = FUNCTION BYTE-LENGTH(GE)
               - FUNCTION BYTE-LENGTH(NE)
           IF D > 1
               DISPLAY "EXPLICIT ALIGNED"
           ELSE
               DISPLAY "EXPLICIT NOT ALIGNED"
           END-IF
           COMPUTE D = FUNCTION BYTE-LENGTH(GI)
               - FUNCTION BYTE-LENGTH(NI)
           IF D > 1
               DISPLAY "IMPLICIT ALIGNED"
           ELSE
               DISPLAY "IMPLICIT NOT ALIGNED"
           END-IF
           STOP RUN.
