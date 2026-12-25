*>--- conformance-case
*> id: pb1280-redefines-character-over-mid-byte-bits
*> rules: [SR-13.18.44.3-15, 2014-SR-13.18.44.2-15,
*>    2002-SR-13.16.42.2-15]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: redefines_character_over_byte_aligned_bits
*> source-format: free
*>---
      *> kb/Work PB1280 - SR15 - a character subject over a bit item that begins at bit 3 of its byte (8.5.1.6.3: the next bit position after a same-level bit item).
      *>   cite.py --check 13.18.44.3 "The description of the subject of the entry shall be such that its required alignment is the same as the alignment" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC 1(3) USAGE BIT.
          05 B PIC 1(8) USAGE BIT.
          05 C REDEFINES B PIC X. *> <<
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
