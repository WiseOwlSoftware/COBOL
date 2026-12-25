      *>--- conformance-case
      *> id: pb5924-level-number-refused-85-control
      *> rules: [1985-SR-IV.2.1.3-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-level-number-refused-85: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LV2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC XX.
          05 B PIC XX.
       66 R RENAMES A THRU B.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO G.
           DISPLAY G.
           STOP RUN.
