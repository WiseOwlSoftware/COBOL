      *>--- conformance-case
      *> id: initialize_binary_zeroes_is_not_the_lowest_character
      *> rules: [GR-11.9.10.4-5]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2023:11.9.10.4 GR5 a): "If BINARY ZEROES is specified, a
      *> string of binary zeros is the specified-fill-character." The
      *> lowest character of the program collating sequence AL is Z, so
      *> LOW-VALUES would fill A with ZZZ (GR5 d). A shall hold three
      *> characters whose bits are all zero.
      *> Fails if BINARY ZEROES fills with the low value character.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7IZ.
       OPTIONS.
           INITIALIZE ALL TO BINARY ZEROES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           IF A = X"000000" DISPLAY "BINARY ZEROS"
           ELSE DISPLAY "ANOTHER FILL" END-IF
           STOP RUN.
