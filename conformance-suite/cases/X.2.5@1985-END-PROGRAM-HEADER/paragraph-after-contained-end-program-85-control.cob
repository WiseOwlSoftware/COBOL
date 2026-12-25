      *>--- conformance-case
      *> id: paragraph-after-contained-end-program-85-control
      *> rules: [1985-GR-X.2.5.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of paragraph-after-contained-end-program-85: the
      *> same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPNXOC.
       PROCEDURE DIVISION.
       P-1.
           CALL "EPNXI".
           DISPLAY "OUTER".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EPNXI.
       PROCEDURE DIVISION.
       I-1.
           DISPLAY "INNER".
           EXIT PROGRAM.
       END PROGRAM EPNXI.
       END PROGRAM EPNXOC.
