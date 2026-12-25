      *>--- conformance-case
      *> id: move-all-symbolic-character-to-numeric
      *> rules: [SR-14.9.25.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-all-symbolic-character-to-numeric-control
      *>---
      *> §2023:14.9.25.3 SR5: an ALL symbolic-character may be moved to
      *> an integer numeric item where it represents a digit. SY is
      *> the character of ordinal position 66 of STANDARD-1, the
      *> letter A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVFNS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1
           SYMBOLIC CHARACTERS SY IS 66 IN STD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
       01 X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE ALL SY TO N.
           DISPLAY "DONE".
           STOP RUN.
