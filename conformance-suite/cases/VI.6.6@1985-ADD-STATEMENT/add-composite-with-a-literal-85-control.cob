      *>--- conformance-case
      *> id: add-composite-with-a-literal-85-control
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-composite-with-a-literal-85: the literal has
      *> eight decimal places, and with the ten integer places of A they
      *> make 18 digits.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCLTC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(10) VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD .00000001 TO A.
           DISPLAY "DONE".
           STOP RUN.
