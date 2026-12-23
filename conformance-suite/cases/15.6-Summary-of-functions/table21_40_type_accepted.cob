      *>--- conformance-case
      *> id: table21_40_type_accepted
      *> rules: [RV-15.6-T21.40]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.40): "INTEGER-OF-DATE
      *> | Int1 | Int | Integer date equivalent of standard date
      *> (YYYYMMDD) in argument-1"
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
               FUNCTION INTEGER-OF-DATE(16010102), 7))
           MOVE R TO E
           DISPLAY E
           STOP RUN.
