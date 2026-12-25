      *>--- conformance-case
      *> id: pb5924-identifier-subscript-unqualified-85-control
      *> rules: [1985-SR-IV.4.3.8.5.1-p2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-identifier-subscript-unqualified-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IDSU-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  T  PIC X(3) OCCURS 3 TIMES.
       01  G2.
           05  T  PIC X(3) OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABC" TO T OF G1 (2).
           DISPLAY T OF G1 (2).
           STOP RUN.
