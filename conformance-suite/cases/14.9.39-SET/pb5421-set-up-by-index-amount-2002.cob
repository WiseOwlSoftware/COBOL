      *>--- conformance-case
      *> id: pb5421-set-up-by-index-amount-2002
      *> rules: [FMT-14.9.39.2, GR-14.9.39.4-2, GR-14.9.39.4-3,
      *>    GR-14.9.39.4-4, 2014-FMT-14.9.35.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB5421, PB7865 - 14.9.39.2 prints
      *>   arithmetic-expression-2 as the Format 2 amount, and an
      *>   arithmetic expression admits numeric items and literals only
      *>   (2002 8.8.1, 2014 8.8.1, 2023 8.8.1.1). So the occurrence
      *>   number of IY and of IDX passes through N, an integer item: IX
      *>   goes from 1 by N, 2, to 3, then by N * 1, an expression, to
      *>   5. Expected: "C" then "E".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5421OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T VALUE "ABCDE".
           05  E PIC X OCCURS 5 INDEXED BY IX IY.
       01  IDX USAGE INDEX.
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SET IY TO 2
           SET N TO IY
           SET IX UP BY N
           DISPLAY E (IX)
           SET IDX TO IY
           SET IY TO IDX
           SET N TO IY
           SET IX UP BY N * 1
           DISPLAY E (IX)
           STOP RUN.
