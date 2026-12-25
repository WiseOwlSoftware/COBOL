      *>--- conformance-case
      *> id: obsolete-2023-move-all-symbolic-digit-integer-control
      *> rules: [SR-14.9.25.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> The control of obsolete-2023-move-all-symbolic-digit-integer:
      *> the program without the obsolete element, which has the place
      *> marked.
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
<<         MOVE 1 TO N.
