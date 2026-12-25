      *>--- conformance-case
      *> id: subtract-corresponding-groups-refusal-control-85
      *> rules: [1985-SR-VI.6.26.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The legal twin of an elementary item in SUBTRACT CORRESPONDING
      *> (§1985:VI.6.26.3 SR1b): both identifiers are groups.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9 VALUE 1.
       01 G2.
          05 A PIC 9 VALUE 5.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SUBTRACT CORRESPONDING G1 FROM G2.
           DISPLAY "OK".
           STOP RUN.
