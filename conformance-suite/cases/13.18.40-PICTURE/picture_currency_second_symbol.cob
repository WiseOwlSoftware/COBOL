      *>--- conformance-case
      *> id: picture_currency_second_symbol
      *> rules: [SR-13.18.40.6-p3, SR-13.18.40.3-26]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.18.40.6 p3 (SR-13.18.40.6-p3): "The
      *> currency symbol when used as a fixed insertion symbol appears
      *> in two columns and two rows. The leftmost column and the
      *> uppermost row for this symbol represent its use as the first or
      *> second symbol in character-string-1."
      *> The currency symbol is the second symbol of the
      *> character-string, after + or -. A compiler allowing it only
      *> first, last or next to last refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSSECOND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E1 PIC +$999.
       01 E2 PIC -$999.
       PROCEDURE DIVISION.
       P1.
           MOVE -12 TO E1 E2.
           DISPLAY "[" E1 "][" E2 "]".
           STOP RUN.
