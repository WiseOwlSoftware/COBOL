      *>--- conformance-case
      *> id: program-attributes-without-an-option-85-control
      *> rules: [1985-SR-IV.2.1.4-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of program-attributes-without-an-option-85: the
      *> same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATTNON-C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "ATTNONA".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATTNONA IS COMMON PROGRAM.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB".
           EXIT PROGRAM.
       END PROGRAM ATTNONA.
       END PROGRAM ATTNON-C.
