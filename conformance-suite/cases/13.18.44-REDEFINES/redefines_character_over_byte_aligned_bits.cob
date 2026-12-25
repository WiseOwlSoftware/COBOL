*>--- conformance-case
*> id: redefines_character_over_byte_aligned_bits
*> rules: [SR-13.18.44.3-15, 2014-SR-13.18.44.2-15,
*>    2002-SR-13.16.42.2-15]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.44.3 SR15: "The description of the subject of the
*> entry shall be such that its required alignment is the same as
*> the alignment of the data item referenced by data-name-2."
*> The control of pb1280-redefines-character-over-mid-byte-bits:
*> the same program with the violation removed (the redefined
*> bits begin at a byte boundary).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C058.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 1(8) USAGE BIT.
          05 B PIC 1(8) USAGE BIT.
          05 C REDEFINES B PIC X.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
