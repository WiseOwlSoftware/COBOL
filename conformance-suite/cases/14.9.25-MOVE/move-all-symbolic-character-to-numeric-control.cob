      *>--- conformance-case
      *> id: move-all-symbolic-character-to-numeric-control
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of
      *> move-all-symbolic-character-to-numeric:
      *> the same program, whose SY is the character of ordinal
      *> position 50 of STANDARD-1, the digit 1: the move is permitted,
      *> and the same obsolete element (§2023:F.2 item 2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNS-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1
           SYMBOLIC CHARACTERS SY IS 50 IN STD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ALL SY TO N.
           DISPLAY R.
           STOP RUN.
