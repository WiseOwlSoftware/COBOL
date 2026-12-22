      *>--- conformance-case
      *> id: table21_16_type_accepted
      *> rules: [RV-15.6-T21.16]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.16): "DATE-OF-INTEGER
      *> | Int1 | Int | Standard date equivalent (YYYYMMDD) of integer
      *> date in argument-1"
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
               FUNCTION DATE-OF-INTEGER(1), 7))
           MOVE R TO E
           DISPLAY E
           STOP RUN.
