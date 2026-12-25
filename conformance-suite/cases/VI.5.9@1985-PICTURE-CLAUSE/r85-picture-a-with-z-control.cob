      *>--- conformance-case
      *> id: r85-picture-a-with-z-control
      *> rules: [1985-SR-VI.5.9.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of r85-picture-a-with-z: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85AZC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC AAXX.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO W.
           DISPLAY "[" W "]".
           STOP RUN.
