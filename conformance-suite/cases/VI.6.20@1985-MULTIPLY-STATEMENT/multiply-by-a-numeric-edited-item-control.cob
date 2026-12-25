      *>--- conformance-case
      *> id: multiply-by-a-numeric-edited-item-control
      *> rules: [1985-SR-VI.6.20.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of multiply-by-a-numeric-edited-item: the same
      *> program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MPYEDOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(2) VALUE 3.
       01  ED PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 4 TO ED.
           MULTIPLY N BY N GIVING ED.
           DISPLAY ED.
           STOP RUN.
