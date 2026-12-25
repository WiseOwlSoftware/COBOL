      *>--- conformance-case
      *> id: pb5924-same-name-separate-programs-85-control
      *> rules: [1985-SR-X.1.3.8.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-same-name-separate-programs-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPMAINC.
       PROCEDURE DIVISION.
       P1.
           CALL "DUPP".
           STOP RUN.
       END PROGRAM DUPMAINC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPP.
       PROCEDURE DIVISION.
       P2.
           DISPLAY "FIRST".
           EXIT PROGRAM.
       END PROGRAM DUPP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DUPQ.
       PROCEDURE DIVISION.
       P3.
           DISPLAY "SECOND".
           EXIT PROGRAM.
       END PROGRAM DUPQ.
