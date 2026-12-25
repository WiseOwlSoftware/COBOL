      *>--- conformance-case
      *> id: pb5924-uniq-ref-ambiguous-85-control
      *> rules: [1985-SR-IV.4.3.8-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-uniq-ref-ambiguous-85: the same program
      *> with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNIQAMB-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  X  PIC X.
       01  G2.
           05  X  PIC X.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO X OF G1.
           DISPLAY X OF G1.
           STOP RUN.
