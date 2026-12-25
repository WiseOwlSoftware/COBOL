      *>--- conformance-case
      *> id: accept_leftmost_characters
      *> rules: [GR-14.9.1.4-4, 2014-GR-14.9.1.3-4,
      *>    2002-GR-14.8.1.3-4, 1985-GR-VI.6.5.4-4, 2002-GR-14.8.1.3-1,
      *>    GR-14.9.1.4-1, 2014-GR-14.9.1.3-1, 1985-GR-VI.6.5.4-1]
      *> accept: {from: 85}
      *> stdin: accept_leftmost_characters.in
      *> source-format: fixed
      *>---
      *> §2023:14.9.1.4 GR4 b): "If the size of the transferred
      *> data exceeds the size of the receiving data item (or the
      *> portion of the receiving data item not yet occupied by
      *> transferred data), only the leftmost characters of the
      *> transferred data are stored in the receiving data item (or in
      *> the portion remaining)." The earlier editions say the same.
      *> The line is 12345678 and X3 has three characters. In one
      *> transfer or in several of any size, X3 takes the first three.
      *> Fails if X3 takes other characters of the line, or if one of
      *> them goes to the item beside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCLEFT23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 X3 PIC X(3) VALUE "...".
          05 AF PIC X(3) VALUE "XYZ".
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT X3
           DISPLAY "[" X3 "][" AF "]"
           STOP RUN.
