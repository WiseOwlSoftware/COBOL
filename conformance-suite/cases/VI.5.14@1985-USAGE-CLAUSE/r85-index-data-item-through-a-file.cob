      *>--- conformance-case
      *> id: r85-index-data-item-through-a-file
      *> rules: [1985-GR-VI.5.14.4-8]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.14.4 GR8: "When a MOVE statement or an input-output
      *> statement that references a group item that contains an index
      *> data item is executed, no conversion of the index data item
      *> takes place."
      *> Two records are written whose index data item stands for the
      *> occurrences 3 and 5, and the index is then set to 1. Each
      *> record that is read gives its occurrence number back: the
      *> index data item went to the file and came back unconverted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85IXIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "p85ixio.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  RX USAGE IS INDEX.
           05  RC PIC X.
       WORKING-STORAGE SECTION.
       01  T.
           05  E PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  N PIC 9.
       01  NX PIC X.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           SET IX TO 3.
           SET RX TO IX.
           MOVE "Q" TO RC.
           WRITE R.
           SET IX TO 5.
           SET RX TO IX.
           MOVE "S" TO RC.
           WRITE R.
           CLOSE F.
           SET IX TO 1.
           OPEN INPUT F.
           PERFORM SHOW-NEXT 2 TIMES.
           CLOSE F.
           STOP RUN.
       SHOW-NEXT.
           READ F AT END DISPLAY "END".
           SET IX TO RX.
           SET N TO IX.
           MOVE N TO NX.
           DISPLAY NX RC.
