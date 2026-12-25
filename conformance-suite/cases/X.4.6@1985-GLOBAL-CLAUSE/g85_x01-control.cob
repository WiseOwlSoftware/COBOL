      *>--- conformance-case
      *> id: g85_x01-control
      *> rules: [1985-SR-X.4.6.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:X.4.6.3 SR2: "In the same Data Division, the data
      *> description entries for any two data items for which the same
      *> data-name is specified must not include the GLOBAL clause."
      *> The program without the violation; the control of g85_x01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85XGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-ITEM GLOBAL PIC X VALUE "A".
       01  H-ITEM GLOBAL PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
