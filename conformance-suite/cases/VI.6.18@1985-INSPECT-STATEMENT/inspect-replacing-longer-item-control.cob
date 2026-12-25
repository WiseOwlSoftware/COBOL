      *>--- conformance-case
      *> id: inspect-replacing-longer-item-control
      *> rules: [1985-SR-VI.6.18.3-7]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-replacing-longer-item:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSZ3-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X(4) VALUE "ABAB".
       01 X2 PIC X(2) VALUE "AB".
       01 X1 PIC X VALUE "A".
       01 X3 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT V REPLACING ALL X1 BY "A".
           DISPLAY "DONE".
           STOP RUN.
