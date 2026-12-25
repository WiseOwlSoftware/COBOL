      *>--- conformance-case
      *> id: move-space-to-numeric-2023
      *> rules: [SR-14.9.25.3-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: move-space-to-numeric-2023-control
      *>---
      *> §2023:14.9.25.3 SR5: "the move of an alphanumeric figurative
      *> constant (SPACE, ...) to either a numeric item or a
      *> numeric-edited item is prohibited." N is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE SPACE TO N.
           DISPLAY "DONE".
           STOP RUN.
