      *>--- conformance-case
      *> id: pb5924-logop-space-required-85-control
      *> rules: [1985-SR-VI.6.3.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-logop-space-required-85: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGOPNSC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  B PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P1.
           IF (A = 1) AND (B = 2) DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
