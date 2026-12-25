      *>--- conformance-case
      *> id: move-space-to-second-receiver-numeric
      *> rules: [2002-SR-14.8.24.2-5, 2014-SR-14.9.24.2-5]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: move-space-to-second-receiver-numeric-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.24.2 SR5, §2014:14.9.24.2 SR5: "The figurative
      *> constant SPACE shall not be moved to a numeric or
      *> numeric-edited item." X may receive SPACE; N, the second
      *> receiving item, is numeric.
      *> Fails if only the first identifier-2 of the statement is
      *> checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  X PIC X(4).
           05  N PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE SPACE TO X N.
           DISPLAY R.
           STOP RUN.
