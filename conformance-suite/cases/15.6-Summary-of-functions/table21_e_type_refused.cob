      *>--- conformance-case
      *> id: table21_e_type_refused
      *> rules: [RV-15.6-T21.21]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.21): "E | | Num | The
      *> value of *e*, the natural base"
      *> The one violation is FUNCTION E, of type numeric, where
      *> FACTORIAL requires an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION FACTORIAL
               (FUNCTION E)
           STOP RUN.
