      *>--- conformance-case
      *> id: table21_39_type_accepted
      *> rules: [RV-15.6-T21.39]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.39):
      *> "INTEGER-OF-BOOLEAN | Bool1 | Int | The numeric value of a
      *> BINARY-DOUBLE item whose bit configuration is the same as
      *> argument-1, right-justified."
      *> The function is used where an operand of the type or class its
      *> row of Table 21 gives is allowed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(9).
       01 E PIC Z(8)9.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL
               (FUNCTION MOD(
               FUNCTION INTEGER-OF-BOOLEAN(B"101"), 7))
           MOVE R TO E
           DISPLAY E
           STOP RUN.
