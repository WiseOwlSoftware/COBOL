      *>--- conformance-case
      *> id: alternate-key-source-numeric
      *> rules: [2002-SR-12.3.4.5.2-2, 2014-SR-12.4.4.5.2-2,
      *>    SR-12.4.5.6.3-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb743-alternate-key-mixed-categories-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR2 (§2014:12.4.4.5.2 SR2 and §2002:12.3.4.5.2
      *> SR2 the same): data-name-2 shall be of category alphanumeric or
      *> national "within a record description entry associated with the
      *> file-name". The one item of SOURCE is numeric, so all items of
      *> SOURCE have one category and only the category itself is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. AKSNUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "AKSNUM.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             ALTERNATE RECORD KEY IS AK SOURCE IS D
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 D PIC 9(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
