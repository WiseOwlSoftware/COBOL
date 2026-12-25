      *>--- conformance-case
      *> id: subtract-corresponding-elementary-receiver-85
      *> rules: [1985-SR-VI.6.26.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: subtract-corresponding-groups-refusal-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.6.26.3 SR1b: "In format 3, each identifier must refer
      *> to a group item." The marked statement names an elementary
      *> item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5SUB2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 A PIC 9 VALUE 1.
       01 G2.
          05 A PIC 9 VALUE 5.
       01 N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SUBTRACT CORRESPONDING G1 FROM N.
           DISPLAY "OK".
           STOP RUN.
