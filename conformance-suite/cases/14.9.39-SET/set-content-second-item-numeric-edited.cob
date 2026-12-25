      *>--- conformance-case
      *> id: set-content-second-item-numeric-edited
      *> rules: [SR-14.9.39.3-31, 2014-SR-14.9.35.2-31]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: set-content-second-item-numeric-edited-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.3 SR31 (§2014:14.9.35.2 SR31): "If
      *> FARTHEST-FROM-ZERO or NEAREST-TO-ZERO is specified,
      *> identifier-14 shall reference a numeric data item". N1 of the
      *> marked statement is numeric. NE, the second item, is
      *> numeric-edited, a category of its own. Fails if only the first
      *> item is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCON2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N1 PIC 9(3) VALUE 1.
       01 N2 PIC 9(2) VALUE 1.
       01 NE PIC ZZ,ZZ9.99.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET CONTENT OF N1 NE TO FARTHEST-FROM-ZERO
           IF N1 = 999 AND N2 = 99 DISPLAY "FARTHEST" END-IF
           STOP RUN.
