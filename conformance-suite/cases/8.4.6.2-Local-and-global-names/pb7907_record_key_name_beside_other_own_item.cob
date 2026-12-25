      *>--- conformance-case
      *> id: pb7907_record_key_name_beside_other_own_item
      *> rules: [GR-8.4.6.2.1-3, FMT-12.4.5.1]
      *> accept: {from: 2002}
      *> requires: [A.3-40]
      *> source-format: fixed
      *>---
      *> kb/Work PB7907 - a record-key-name is one of the names of
      *> 8.4.6.2.1, ranked with the names of every other class.
      *> 8.4.6.2.1 GR1: the set is "all names that are defined in
      *> source element B and all global names" of its containers; GR3
      *> a) "If the name is declared in source element B, the item in
      *> source element B is the referenced item", b) else the nearest
      *> container's. 8.4.6.2.4: a record-key-name is "global if the
      *> GLOBAL clause is specified in the file description entry for
      *> that file". COBOL-2002: 8.4.5.1 and 8.4.5.1.3; COBOL-2014:
      *> 8.4.5.1 and 8.4.5.1.3, the same words.
      *> The control of
      *> pb7907_own_data_item_hides_container_global_record_key_name:
      *> the contained program's item has another name, so SKEY is the
      *> record-key-name of the GLOBAL file of its container.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907CTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN "PB7907CTL.DAT" INDEXED ACCESS DYNAMIC
             RECORD KEY SKEY SOURCE IS F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F GLOBAL.
       01 FR.
         05 F1 PIC X(2).
         05 F-D PIC X(2).
         05 F2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE "AAf1BB" TO FR  WRITE FR
           MOVE "CCf2DD" TO FR  WRITE FR
           CLOSE F
           CALL "PB7907CTLI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907CTLI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OWNKEY PIC X(4) VALUE "AABB".
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           MOVE "AA__BB" TO FR
           READ F KEY IS SKEY
             INVALID KEY DISPLAY "BAD"
             NOT INVALID KEY DISPLAY OWNKEY " " F-D
           END-READ
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM PB7907CTLI.
       END PROGRAM PB7907CTL.
