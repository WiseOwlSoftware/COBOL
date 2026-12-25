      *>--- conformance-case
      *> id: inspect-converting-repeated-character
      *> rules: [1985-SR-VI.6.18.3-10]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-converting-repeated-character-control
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPCVRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X(4) VALUE "ABAB".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         INSPECT Y CONVERTING "AA" TO "BC".
           DISPLAY Y.
           STOP RUN.
