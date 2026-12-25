      *>--- conformance-case
      *> id: move-space-to-numeric
      *> rules: [2002-SR-14.8.24.2-5, 2014-SR-14.9.24.2-5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: move-space-to-numeric-control
      *>---
      *> §2002:14.8.24.2 SR5, §2014:14.9.24.2 SR5: "The figurative
      *> constant SPACE shall not be moved to a numeric or
      *> numeric-edited item." N is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE SPACE TO N.
           DISPLAY "DONE".
           STOP RUN.
