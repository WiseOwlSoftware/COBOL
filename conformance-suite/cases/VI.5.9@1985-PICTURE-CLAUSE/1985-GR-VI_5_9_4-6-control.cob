      *>--- conformance-case
      *> id: 1985-GR-VI_5_9_4-6-control
      *> rules: [1985-GR-VI.5.9.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_5_9_4-6: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC Z(17)9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
