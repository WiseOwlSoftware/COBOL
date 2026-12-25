      *>--- conformance-case
      *> id: 1985-GR-IV_4_3_2_1-p5-control
      *> rules: [1985-GR-IV.4.3.2.1-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-IV_4_3_2_1-p5: the same program with
      *> the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L77SUB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W77. 05 W77-A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W77.
           STOP RUN.
