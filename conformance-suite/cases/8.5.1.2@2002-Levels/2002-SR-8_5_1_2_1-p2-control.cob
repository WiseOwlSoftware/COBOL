      *>--- conformance-case
      *> id: 2002-SR-8_5_1_2_1-p2-control
      *> rules: [2002-SR-8.5.1.2.1-p2, SR-8.5.1.3.2-p2,
      *>    1985-SR-IV.4.3.2.1-p2, 2014-SR-8.5.1.2.1-p2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-8_5_1_2_1-p2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LVLTST-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 A PIC X VALUE "A".
           05 B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY G.
           STOP RUN.
