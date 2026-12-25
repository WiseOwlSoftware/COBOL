      *>--- conformance-case
      *> id: obsolete-2023-move-all-symbolic-digit-integer
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> flag: {kind: obsolete, at: {from: 2023}}
      *> control: obsolete-2023-move-all-symbolic-digit-integer-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.25.3 SR5: moving "an ALL symbolic-character
      *> figurative constant representing a digit" to an integer numeric
      *> item is legal and "an obsolete feature". SY is the character of
      *> ordinal position 50 of STANDARD-1, the digit 1.
      *> §2023:4.2.13: a warning mechanism is "to indicate use of an
      *> obsolete element". The program is legal, runs, and has the
      *> element at the marked line alone; no control reaches it. A
      *> compiler that indicates only ALL "literal" is silent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSSYM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1
           SYMBOLIC CHARACTERS SY IS 50 IN STD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
       NOT-REACHED-P.
<<         MOVE ALL SY TO N.
