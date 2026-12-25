      *>--- conformance-case
      *> id: pb5924-outer-refs-contained-data-name-85-control
      *> rules: [1985-SR-X.1.3.8.2-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of pb5924-outer-refs-contained-data-name-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER-C.
       PROCEDURE DIVISION.
       P1.
           CALL "INNER".
           DISPLAY "OUT".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  INNER-X GLOBAL PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P2.
           DISPLAY INNER-X.
           EXIT PROGRAM.
       END PROGRAM INNER.
       END PROGRAM OUTER-C.
