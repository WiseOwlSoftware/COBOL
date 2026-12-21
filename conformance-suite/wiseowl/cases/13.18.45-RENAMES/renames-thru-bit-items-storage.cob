      *>--- conformance-case
      *> id: renames-thru-bit-items-storage
      *> rules: [GR-13.18.45.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.45.4 GR2 (§2002:13.16.43.3 GR2): with THROUGH,
      *> data-name-1 "defines an alphanumeric group item" over the
      *> record's storage from data-name-2 through data-name-3, and
      *> same-level bit items are aligned "at the next bit position"
      *> (§2023:8.5.1.6.3), so two 4-bit items share one byte. The alias
      *> is that storage, never the bits written as characters. The
      *> characters it reads are WiseOwl COBOL's: eight bits a
      *> character position, a bit run packed high-order bit first
      *> (docs/CONFORMANCE.md D-USAGE-BIT; the portable round trip is
      *> cases/13.18.45-RENAMES/renames-thru-bit-items-round-trip):
      *>   - RN over B"1010" B"0101" moved to a group of the same
      *>     layout leaves 1010 0101 (a group move copies the byte);
      *>   - RA over B"0100" B"0001" is the one byte X"41", "A", of
      *>     length 1;
      *>   - RB, the same bits through X1 "P", is "AP", length 2;
      *>   - RC, X1 through X2 after the packed bits, is "PQR"
      *>     (B"01010001" is "Q");
      *>   - stores through the alias reach the bits: "ab" into RB
      *>     leaves B1 0110, B2 0001 ("a") and X1 "b"; "xyz" into RC
      *>     leaves B3 01111001 ("y");
      *>   - RA then compares equal to "a".
      *> Each leg fails if the alias carries a bit as a character
      *> position or gives each bit item a byte of its own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RNBITS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RECN.
          05 N1 PIC 1(4) USAGE BIT VALUE B"1010".
          05 N2 PIC 1(4) USAGE BIT VALUE B"0101".
       66 RN RENAMES N1 THRU N2.
       01 REC.
          05 B1 PIC 1(4) USAGE BIT VALUE B"0100".
          05 B2 PIC 1(4) USAGE BIT VALUE B"0001".
          05 X1 PIC X VALUE "P".
          05 G1.
             10 B3 PIC 1(8) USAGE BIT VALUE B"01010001".
          05 X2 PIC X VALUE "R".
       66 RA RENAMES B1 THRU B2.
       66 RB RENAMES B1 THRU X1.
       66 RC RENAMES X1 THRU X2.
       01 REC2.
          05 C1 PIC 1(4) USAGE BIT.
          05 C2 PIC 1(4) USAGE BIT.
       01 T PIC X(3).
       01 E PIC 9.
       PROCEDURE DIVISION.
           MOVE RN TO REC2
           DISPLAY "RN " C1 " " C2
           MOVE RA TO T
           MOVE FUNCTION LENGTH(RA) TO E
           DISPLAY "RA " T " " E
           MOVE RB TO T
           MOVE FUNCTION LENGTH(RB) TO E
           DISPLAY "RB " T " " E
           MOVE RC TO T
           MOVE FUNCTION LENGTH(RC) TO E
           DISPLAY "RC " T " " E
           MOVE "ab" TO RB
           DISPLAY "B1 " B1 " B2 " B2 " X1 " X1
           MOVE "xyz" TO RC
           DISPLAY "X1 " X1 " B3 " B3 " X2 " X2
           IF RA = "a"
               DISPLAY "RA = a"
           ELSE
               DISPLAY "RA NOT = a"
           END-IF
           STOP RUN.
