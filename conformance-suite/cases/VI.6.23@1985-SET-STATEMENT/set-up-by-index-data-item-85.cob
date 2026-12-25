      *>--- conformance-case
      *> id: set-up-by-index-data-item-85
      *> rules: [1985-SR-VI.6.23.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: set-up-by-index-data-item-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.23.3 SR3: "Identifier-3 must reference an elementary
      *> numeric integer." XD is an index data item. SR2 admits one as
      *> identifier-1 and identifier-2, and not as identifier-3. Fails
      *> if the condition of SR2 is used for identifier-3 too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETUPXD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 9 INDEXED BY IX.
       01  XD USAGE IS INDEX.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SET XD TO IX.
<<         SET IX UP BY XD.
           DISPLAY "DONE".
           STOP RUN.
