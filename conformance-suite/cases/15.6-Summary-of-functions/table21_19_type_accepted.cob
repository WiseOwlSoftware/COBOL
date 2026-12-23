      *>--- conformance-case
      *> id: table21_19_type_accepted
      *> rules: [RV-15.6-T21.19]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.19): "DAY-TO-YYYYDDD
      *> | Int1, Int2, Int3 | Int | Argument-1 converted from YYDDD to
      *> YYYYDDD based on the values of argument-2 and argument-3"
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
               FUNCTION DAY-TO-YYYYDDD(1, 0, 1900), 7))
           MOVE R TO E
           DISPLAY E
           STOP RUN.
