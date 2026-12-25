      *>--- conformance-case
      *> id: inspect-converting-repeated-character-control
      *> rules: [1985-SR-VI.6.18.3-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of
      *> inspect-converting-repeated-character:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCVRP-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT Y CONVERTING "AB" TO "BC".
           DISPLAY Y.
           STOP RUN.
