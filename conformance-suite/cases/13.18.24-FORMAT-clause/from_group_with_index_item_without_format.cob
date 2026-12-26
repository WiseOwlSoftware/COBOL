      *>--- conformance-case
      *> id: from_group_with_index_item_without_format
      *> rules: [2002-SR-13.16.22.2-3, 2014-SR-13.18.24.2-3,
      *>    SR-13.18.24.3-3]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:13.18.24.3 SR3 (§2014:13.18.24.2 SR3, §2002:13.16.22.2
      *> SR3): items of class index "shall not be specified in a record
      *> description entry associated with a file description entry in
      *> which a FORMAT clause is specified or in the data description
      *> entry of the identifier specified in a FROM phrase in a
      *> REWRITE or WRITE statement referencing that file description
      *> entry." F has no FORMAT clause, so its record and the group S
      *> of the FROM phrases may hold an index data item. The record is
      *> ABCD after the WRITE statement and WXYZ after the REWRITE
      *> statement. Fails if a FROM operand with such an item is
      *> refused whatever the file, or if the statements do not move S
      *> to the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FROMIDX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fromidx.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05  RA PIC X(4).
           05  RX USAGE INDEX.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  E PIC X OCCURS 3 TIMES INDEXED BY IX.
       01  S.
           05  SA PIC X(4).
           05  SX USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 2
           SET SX TO IX
           MOVE "ABCD" TO SA
           OPEN OUTPUT F
           WRITE R FROM S
           CLOSE F
           PERFORM SHOW-P
           MOVE "WXYZ" TO SA
           OPEN I-O F
           READ F
           REWRITE R FROM S
           CLOSE F
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           OPEN INPUT F
           MOVE SPACES TO RA
           READ F
           DISPLAY RA
           CLOSE F.
