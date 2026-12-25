      *>--- conformance-case
      *> id: l1c04_corr_arith_numeric_pairs
      *> rules: [GR-14.7.6-3, 1985-GR-VI.6.4.3-2, 2014-GR-14.7.5-3,
      *>    2002-GR-14.6.5-3]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> ISO §2023:14.7.6 GR3 — ADD/SUBTRACT CORRESPONDING pairs a
      *>   same-named item only when BOTH are numeric data items.
      *> cite.py --check 14.7.6 "In an ADD or SUBTRACT statement, both
      *>   of the data items are numeric data items" -> OK §2023:14.7.6 GR3
      *> Categories of the namesakes (G1 sender / G2 receiver):
      *>   A  9(3) / 9(3)            both numeric      -> pair
      *>   C  X(3) / 9(3)            sender alphanumeric
      *>   D  9(3) / ZZ9             receiver numeric-edited
      *>   E  9(3) / 9(3) BLANK WHEN ZERO  receiver numeric-edited
      *> cite.py --check 8.5.2.12 "An elementary data item described as
      *>   numeric by its PICTURE character-string and not described
      *>   with a BLANK WHEN ZERO clause" -> OK §2023:8.5.2.12 GR1
      *> cite.py --check 8.5.2.3 "An elementary data item described as
      *>   alphanumeric by its PICTURE character-string"
      *>   -> OK §2023:8.5.2.3 GR1
      *> cite.py --check 8.5.2.13 "A data item described as
      *>   numeric-edited by its PICTURE character-string"
      *>   -> OK §2023:8.5.2.13 GR1
      *> cite.py --check 8.5.2.13 "A data item described as numeric by
      *>   its PICTURE character-string and described with a BLANK WHEN
      *>   ZERO clause" -> OK §2023:8.5.2.13 GR2
      *> Start: G1 A=5 C="007" D=5 E=5; G2 A=10 C=10 D=" 10" E=10.
      *>   "ADD A= 15 C= 10 D= 10 E=010"  only A pairs: 10+5 = 15.
      *>   "SUB A= 10 C= 10 D= 10 E=010"  SUBTRACT CORRESPONDING G1
      *>                                  FROM G2: only A, 15-5 = 10.
      *> A and C of G2 are shown through A-E1 and C-E1 (PIC ZZ9); D and
      *>   E of G2 are numeric-edited and are DISPLAYed as they are.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C04L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9(3).
          05 C PIC X(3).
          05 D PIC 9(3).
          05 E PIC 9(3).
       01 G2.
          05 A PIC 9(3).
          05 C PIC 9(3).
          05 D PIC ZZ9.
          05 E PIC 9(3) BLANK WHEN ZERO.
       01  A-E1 PIC ZZ9.
       01  C-E1 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO A OF G1 D OF G1 E OF G1.
           MOVE "007" TO C OF G1.
           MOVE 10 TO A OF G2 C OF G2 D OF G2 E OF G2.
           ADD CORRESPONDING G1 TO G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           DISPLAY "ADD A=" A-E1 " C=" C-E1 " D=" D OF G2
                   " E=" E OF G2.
           SUBTRACT CORRESPONDING G1 FROM G2.
           MOVE A OF G2 TO A-E1
           MOVE C OF G2 TO C-E1
           DISPLAY "SUB A=" A-E1 " C=" C-E1 " D=" D OF G2
                   " E=" E OF G2.
           STOP RUN.
