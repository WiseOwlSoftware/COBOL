      *>--- conformance-case
      *> id: pb9231-redefines-across-lower-level-85
      *> rules: [1985-SR-VI.5.10.3-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §1985:VI.5.10.3 SR10: no entry having a level-number
      *> numerically lower than that of data-name-2 and the subject of
      *> the entry may occur between their data description entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9231R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
          05 G.
             10 B PIC XX.
          05 C.
             10 D REDEFINES B PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "X".
           STOP RUN.
