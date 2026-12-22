      *>--- conformance-case
      *> id: variance_in_integer_position_refused
      *> rules: [RV-15.98.1-p2]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.98.1 p2 (RV-15.98.1-p2): "The type
      *> of this function is numeric."
      *> The one violation is FUNCTION VARIANCE where an integer operand
      *> is required: its type is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VARNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION MOD(FUNCTION VARIANCE(1 3) 10)
           STOP RUN.
