      *>--- conformance-case
      *> id: operand-alone-after-a-class-condition-85-control
      *> rules: [1985-GR-VI.6.3.3-p3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of operand-alone-after-a-class-condition-85: the
      *> literal stands before the class condition and takes A = 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPALCCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 1.
       01  X PIC X VALUE "5".
       PROCEDURE DIVISION.
       P1.
           IF A = 2 OR 1 OR X NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
