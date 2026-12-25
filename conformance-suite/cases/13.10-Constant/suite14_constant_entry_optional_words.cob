      *>--- conformance-case
      *> id: suite14_constant_entry_optional_words
      *> rules: [FMT-13.10.2, 2014-FMT-13.10.1, 2002-FMT-13.9.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> A constant entry has the level-number 1 or 01, and the words
      *> IS, AS and OF may be omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W19OY52G.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       1 C-A CONSTANT GLOBAL 5.
       01 C-C CONSTANT IS GLOBAL AS C-A.
       1 C-D CONSTANT AS C-A * 2 + 1.
       01 X PIC X(7).
       01 C-E CONSTANT LENGTH X.
       01 C-F CONSTANT AS LENGTH OF X.
       01 C-G CONSTANT BYTE-LENGTH X.
       01 C-H CONSTANT AS BYTE-LENGTH OF X.
       01 E PIC 99/99/99/99.
       01 F PIC 9/9/9.
       01 N PIC 9(8).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE N = C-A * 1000000 + C-C * 10000 + C-D * 100 + C-E
           MOVE N TO E
           DISPLAY E
           COMPUTE N = C-F * 100 + C-G * 10 + C-H
           MOVE N TO F
           DISPLAY F
           STOP RUN.
