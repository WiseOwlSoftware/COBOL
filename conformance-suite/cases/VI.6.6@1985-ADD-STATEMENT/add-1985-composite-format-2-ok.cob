      *>--- conformance-case
      *> id: add-1985-composite-format-2-ok
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-1985-composite-format-2:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP2-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(10) VALUE 1.
       01 B PIC V9(8) VALUE 0.
       01 C PIC 9(9)V9(9).
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A B GIVING C
           DISPLAY "DONE"
           STOP RUN.
