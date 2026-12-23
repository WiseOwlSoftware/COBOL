      *>--- conformance-case
      *> id: table21_e_type_control
      *> rules: [RV-15.6-T21.21]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:15.6 (RV-15.6-T21.21): "E | | Num | The
      *> value of *e*, the natural base"
      *> The control of table21_e_type_refused: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC S9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION E
           DISPLAY "OK"
           STOP RUN.
