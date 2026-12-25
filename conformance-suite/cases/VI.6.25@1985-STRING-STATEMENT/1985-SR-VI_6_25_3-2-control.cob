      *>--- conformance-case
      *> id: 1985-SR-VI_6_25_3-2-control
      *> rules: [1985-SR-VI.6.25.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-SR-VI_6_25_3-2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTSTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC X(5) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STRING "5" DELIMITED BY SIZE INTO R.
           DISPLAY R.
           STOP RUN.
