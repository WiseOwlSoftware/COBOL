      *>--- conformance-case
      *> id: global-redefinition-leaves-its-object-local-85
      *> rules: [1985-GR-X.4.6.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.4 GR3: "it is only the subject of that REDEFINES
      *> clause which possesses the global attribute"
      *> In the middle program TRDM the subject Y of a REDEFINES clause
      *> is GLOBAL and its object X is not. The inner program TRDI
      *> declares neither: Y is that of TRDM, and X is the global X of
      *> the outer program TRDO.
      *> A compiler that makes the object global too prints MIDDL for
      *> both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRDO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X GLOBAL PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       P-O.
           CALL "TRDM".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRDM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(5) VALUE "MIDDL".
       01  Y REDEFINES X GLOBAL PIC X(5).
       PROCEDURE DIVISION.
       P-M.
           CALL "TRDI".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRDI.
       PROCEDURE DIVISION.
       P-I.
           DISPLAY "I X=" X.
           DISPLAY "I Y=" Y.
           EXIT PROGRAM.
       END PROGRAM TRDI.
       END PROGRAM TRDM.
       END PROGRAM TRDO.
