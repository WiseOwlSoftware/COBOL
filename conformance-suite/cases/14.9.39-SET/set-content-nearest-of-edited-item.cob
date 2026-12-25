      *>--- conformance-case
      *> id: set-content-nearest-of-edited-item
      *> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set-content-nearest-of-edited-item-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR31 (§2014:14.9.35.2 SR31): "If
      *> FARTHEST-FROM-ZERO or NEAREST-TO-ZERO is specified,
      *> identifier-14 shall reference a numeric data item". E is
      *> numeric-edited.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETNEARE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET CONTENT OF E TO NEAREST-TO-ZERO
           DISPLAY "DONE"
           STOP RUN.
