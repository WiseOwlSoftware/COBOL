      *>--- conformance-case
      *> id: 1985-GR-VI_5_9_5-3-control
      *> rules: [1985-GR-VI.5.9.5-3, 1985-GR-VI.5.9.5-9, 1985-GR-VI.5.9.4-6]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-VI_5_9_5-3: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICTESTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC $$$$$9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
