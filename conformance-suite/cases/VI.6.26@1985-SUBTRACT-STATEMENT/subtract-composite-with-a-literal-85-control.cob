      *>--- conformance-case
      *> id: subtract-composite-with-a-literal-85-control
      *> rules: [1985-SR-VI.6.26.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of subtract-composite-with-a-literal-85: the
      *> literal has eight decimal places, and with the ten integer
      *> places of A they make 18 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCLTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(10) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT .00000001 FROM A.
           DISPLAY "DONE".
           STOP RUN.
