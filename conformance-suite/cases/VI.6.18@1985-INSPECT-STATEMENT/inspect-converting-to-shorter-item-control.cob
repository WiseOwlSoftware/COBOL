      *>--- conformance-case
      *> id: inspect-converting-to-shorter-item-control
      *> rules: [1985-SR-VI.6.18.3-9]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-converting-to-shorter-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ7-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT V CONVERTING "ABC" TO X3.
           DISPLAY "DONE".
           STOP RUN.
