      *>--- conformance-case
      *> id: GR-8_5_1_1-p2-hexadecimal
      *> rules: [GR-8.5.1.1-p2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.1 p2: "The hexadecimal literal formats specify the
      *> bit patterns to be used at runtime." §2023:8.3.3.2.4 GR4: each
      *> character has "the bit configuration specified by one
      *> occurrence of hex-character-sequence-1".
      *> Derivation: C1 is 1100 0001 and 5A is 0101 1010; A3 is 1010
      *> 0011. The bit item B redefines the two characters, so it shows
      *> the pattern whatever the characters are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEXBITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(2).
       01  B REDEFINES A PIC 1(16) USAGE BIT.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE X"C15A" TO A
           IF B = B"1100000101011010" DISPLAY "C15A"
           ELSE DISPLAY "OTHER 1" END-IF
           MOVE X"5AA3" TO A
           IF B = B"0101101010100011" DISPLAY "5AA3"
           ELSE DISPLAY "OTHER 2" END-IF
           STOP RUN.
