      *>--- conformance-case
      *> id: pb9231-redefines-across-lower-level-85-control
      *> rules: [1985-SR-VI.5.10.3-10]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.10.3 SR10: "No entry having a level-number
      *> numerically lower than the level-number of data-name-2 and the
      *> subject of the entry may occur between the data description
      *> entries of data-name-2 and the subject of the entry." The
      *> program without the violation; the control of
      *> pb9231-redefines-across-lower-level-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBAC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05  G.
               10  B PIC XX.
           05  C.
               10  D PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
