      *>--- conformance-case
      *> id: table21_20_alpha_accepted
      *> rules: [RV-15.6-T21.20]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.20): "DISPLAY-OF |
      *> Nat1, Alph2 or Anum2 | Anum | Usage display representation of
      *> argument argument-1. Argument-2, if specified, is an
      *> alphanumeric character to be used when no alphanumeric
      *> character corresponds to a national character in argument-1"
      *> The function is used where an operand of the type or class its
      *> row of Table 21 gives is allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N(3) VALUE N"ABC".
       01 A PIC A VALUE "Z".
       01 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION DISPLAY-OF(N, A) TO R
           DISPLAY R
           STOP RUN.
