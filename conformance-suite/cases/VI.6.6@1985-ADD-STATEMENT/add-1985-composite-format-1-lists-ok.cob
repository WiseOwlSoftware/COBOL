      *>--- conformance-case
      *> id: add-1985-composite-format-1-lists-ok
      *> rules: [1985-SR-VI.6.6.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of add-1985-composite-format-1-second-sender and
      *> add-1985-composite-format-1-second-receiver: the same program
      *> with the violations removed.
      *> §1985:VI.6.6.3 SR3: each composite has 18 digits, 9 or 10
      *> integer digits and 9 or 8 decimal places. ADD B TO C U leaves
      *> 2 + 4 = 6 in C; S stays 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ADDCP1-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC 9(9) VALUE 1.
       01 B PIC 9(10) VALUE 2.
       01 S PIC 9(9) VALUE 3.
       01 C PIC 9(9) VALUE 4.
       01 T PIC V9(9) VALUE .5.
       01 U PIC V9(8) VALUE .5.
       01 CE PIC Z9.
       01 SE PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           ADD A S TO T.
           ADD B TO C U.
           MOVE C TO CE.
           MOVE S TO SE.
           DISPLAY CE " " SE.
           STOP RUN.
