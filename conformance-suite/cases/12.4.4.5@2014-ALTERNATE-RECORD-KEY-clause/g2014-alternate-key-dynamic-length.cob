      *>--- conformance-case
      *> id: g2014-alternate-key-dynamic-length
      *> rules: [2014-SR-12.4.4.5.2-3, SR-12.4.5.6.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: g2014-alternate-key-dynamic-length-control
      *> requires: [A.3-40, A.4.5]
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.5.2 SR3 - "Data-name-1 and data-name-2 shall not
      *> reference a variable-length data item": the key D is a
      *> dynamic-length elementary item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3DB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "A3DB.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             ALTERNATE RECORD KEY IS D
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 D PIC X DYNAMIC LENGTH LIMIT 4.
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
