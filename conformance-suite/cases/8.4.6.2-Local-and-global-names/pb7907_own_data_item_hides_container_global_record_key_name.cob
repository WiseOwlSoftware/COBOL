      *>--- conformance-case
      *> id: pb7907_own_data_item_hides_container_global_record_key_name
      *> rules: [GR-8.4.6.2.1-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "which
      *>     declaration a name refers to is read in the text"}
      *> control: pb7907_record_key_name_beside_other_own_item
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
      *> The contained program declares a data item SKEY, so its SKEY is
      *> that item by GR3 a), which is no key of the file: the READ
      *> statement (its sequence number area reads <<) is refused:
      *> "Data-name-1 or record-key-name-1 shall be specified in the
      *> RECORD KEY clause or an ALTERNATE RECORD KEY clause" of the
      *> file (14.9.30.3 SR11). The control names the item otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907HID.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN "PB7907HID.DAT" INDEXED ACCESS DYNAMIC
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
           CALL "PB7907HIDI"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7907HIDI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SKEY PIC X(4) VALUE "AABB".
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT F
           MOVE "AA__BB" TO FR
<<         READ F KEY IS SKEY
             INVALID KEY DISPLAY "BAD"
             NOT INVALID KEY DISPLAY SKEY " " F-D
           END-READ
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM PB7907HIDI.
       END PROGRAM PB7907HID.
