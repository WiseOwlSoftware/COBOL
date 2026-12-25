      *>--- conformance-case
      *> id: copy-replacing-later-subscript-arithmetic-control
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [CPYSUB2D.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-replacing-later-subscript-arithmetic:
      *> the second subscript of text-1 is an identifier plus an integer.
      *> Text-1 matches T(I, I + 1), which is element (1, 2), b, and
      *> becomes element (2, 2), d; T(I, I) stays, a. An unreplaced text
      *> displays ba.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPYSUB2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TT VALUE "abcd".
          05 R OCCURS 2.
             10 T PIC X OCCURS 2.
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYSUB2D REPLACING T(I, I + 1) BY T(2, 2).
           STOP RUN.
