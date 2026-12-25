      *>--- conformance-case
      *> id: 2014-SR-12_4_4_5_2-5
      *> rules: [2014-SR-12.4.4.5.2-5, SR-12.4.5.6.3-5,
      *>    2002-SR-12.3.4.5.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_5_2-5-control
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.6.3 SR5 (§2014:12.4.4.5.2 SR5 and §2002:12.3.4.5.2
      *> SR5 the same): "If the indexed file contains variable-length
      *> records, each data-name-1 and data-name-2 shall be contained
      *> within the first x bytes of the record, where x equals the
      *> minimum record size specified for the file." The minimum is 8.
      *> B, bytes 4 to 6, is inside; C, bytes 7 to 9, begins inside and
      *> ends outside.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A5D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "a5d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
<<             ALTERNATE RECORD KEY IS AK SOURCE IS B C
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F RECORD IS VARYING IN SIZE FROM 8 TO 12 CHARACTERS.
       01 R.
          05 K PIC X(3).
          05 B PIC X(3).
          05 C PIC X(3).
          05 D PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
