      *>--- conformance-case
      *> id: 1985-SR-VI_5_15_3-4
      *> rules: [1985-SR-VI.5.15.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VI_5_15_3-4-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR4: "The VALUE clause must not be specified
      *> in any entry which is part of the description or redefinition
      *> of an external data record." EXT-FLD is part of an external
      *> record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBBF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EXT-REC EXTERNAL.
<<         05  EXT-FLD PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
