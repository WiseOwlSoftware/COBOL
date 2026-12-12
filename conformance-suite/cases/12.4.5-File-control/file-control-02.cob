      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5069_external_padding_agrees
      *> rules: [GR-12.4.5.3-1]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB5069 - 1985:VII.2.7.4 GR6: "all PADDING CHARACTER clauses in the run unit which are associated with that
      *> file connector must have the same specifications. If data-name-1 is specified, it must reference an external data
      *> item." (2002:12.3.4.3 GR1 h)). Both entries name EXT-PAD, an EXTERNAL one-character item. The clause is deleted
      *> from 2014. A, then B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               PADDING CHARACTER IS EXT-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-PAD IS EXTERNAL PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
           CALL "PB5069G".
           EXIT PROGRAM.
       END PROGRAM PB5069F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               PADDING CHARACTER IS EXT-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-PAD IS EXTERNAL PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "B".
           EXIT PROGRAM.
       END PROGRAM PB5069G.
      *>--- test
      *> id: pb5733_external_alternate_keys_agree
      *> rules: [GR-12.4.5.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5733 - 2023:12.4.5.3 GR1: "all file control entries in the run unit that reference this file
      *> connector shall have" the same data description entry and relative location for each alternate record key and
      *> the same number of alternate record keys (1985:IX.2.5.4 GR5; 2002:12.3.4.3 GR1). Two programs describe one
      *> EXTERNAL indexed file with the same TWO alternate keys, one WITH DUPLICATES. The file connector is one, so it
      *> has two alternate keys, not four: B's OPEN INPUT succeeds and a READ by the SECOND alternate key
      *> A2 finds record 2 through the one set of keys. A run that registered the keys again ends the run unit
      *> with status 39 on that OPEN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5733A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5733X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               ALTERNATE RECORD KEY IS A1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS A2.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1.
           05  K1 PIC X(2).
           05  A1 PIC X(2).
           05  A2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "01AAXX" TO R1.
           WRITE R1 INVALID KEY DISPLAY "W1".
           MOVE "02AAYY" TO R1.
           WRITE R1 INVALID KEY DISPLAY "W2".
           CLOSE XF.
           DISPLAY "A DONE".
           CALL "PB5733B".
           EXIT PROGRAM.
       END PROGRAM PB5733A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5733B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5733X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K1
               ALTERNATE RECORD KEY IS A1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS A2.
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1.
           05  K1 PIC X(2).
           05  A1 PIC X(2).
           05  A2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT XF.
           MOVE "YY" TO A2.
           READ XF KEY IS A2 INVALID KEY DISPLAY "NOTFOUND".
           DISPLAY R1.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM PB5733B.
      *>--- test
      *> id: pb5857-external-file-status-other-positions
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5857 (the FILE STATUS arm of the same identity).
      *> §2023:14.8.4.2: "For each external file connector, the file
      *> status, linage and relative key data items shall be external
      *> data items and shall refer to the same corresponding storage in
      *> each runtime element for which the file connector is used."
      *> EXT-FS is positions 1-2 of the external record EXT-STAT in
      *> PB5857E and positions 3-4 in PB5857F: the same name, other
      *> storage, so the two FILE STATUS items are not the same
      *> corresponding external data item and the program is refused with
      *> COBOL1573. A compiler that compares the names alone accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5857E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-SEQ ASSIGN TO "pb5857fs.dat"
               FILE STATUS IS EXT-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-SEQ IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-STAT IS EXTERNAL.
           05  EXT-FS  PIC XX.
           05  FILLER  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-SEQ.
           CLOSE EXT-SEQ.
           CALL "PB5857F".
           STOP RUN.
       END PROGRAM PB5857E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5857F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-SEQ ASSIGN TO "pb5857fs.dat"
               FILE STATUS IS EXT-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-SEQ IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-STAT IS EXTERNAL.
           05  FILLER  PIC XX.
           05  EXT-FS  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-SEQ.
           CLOSE EXT-SEQ.
           GOBACK.
       END PROGRAM PB5857F.
      *>--- test
      *> id: pb5888-external-linage-record-name-punctuation
      *> rules: [GR-12.4.5.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5888, review R2-1. Both programs describe the external
      *> record externalized AS "A;!|1:B" (§2023:13.18.22.4 GR5: literal-1
      *> is the externalized name, any character-string) and name its L
      *> in the LINAGE clause of one EXTERNAL file: the same external data
      *> item, "the same corresponding storage in each runtime element"
      *> (§2023:14.8.4.2), so the CALL raises no
      *> EC-EXTERNAL-DATA-MISMATCH and prints IN-B then CALL-OK. The
      *> name holds ';' and '!' (the old run-time reader split the
      *> reference on ';' and took a '!' token for a non-external item)
      *> and '|' and ':' (the separators of the identity key, which its
      *> length prefixes guard). The leg fails on CALL-EXCEPTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5888L.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "pb5888l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRF IS EXTERNAL LINAGE IS L LINES.
       01 PRF-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LREC IS EXTERNAL AS "A;!|1:B".
          05 L PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           MOVE 20 TO L.
           CALL "PB5888M"
               ON EXCEPTION DISPLAY "CALL-EXCEPTION"
               NOT ON EXCEPTION DISPLAY "CALL-OK"
           END-CALL.
           GOBACK.
       END PROGRAM PB5888L.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5888M.
       >>TURN EC-EXTERNAL-DATA-MISMATCH CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRF ASSIGN TO "pb5888l.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PRF IS EXTERNAL LINAGE IS L LINES.
       01 PRF-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 LREC IS EXTERNAL AS "A;!|1:B".
          05 L PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "IN-B".
           GOBACK.
       END PROGRAM PB5888M.
      *>--- test
      *> id: pb5888-external-relative-key-record-as-literal
      *> rules: [GR-12.4.5.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5888. §2023:13.18.22.4 GR5: "If literal-1 is not
      *> specified, the externalized name of the file connector or record
      *> is the name specified in the file description entry or the
      *> data-name format of the entry-name clause"; with literal-1 it is
      *> literal-1. KA in PB5888E and KB in PB5888F both write AS
      *> "PB5888KEYS", so they describe one external record, and REL-KEY
      *> is positions 1-4 of it in both (under groups GA and GB): the
      *> same corresponding external data item (§2023:14.8.4.2, "shall
      *> refer to the same corresponding storage"), so the program is
      *> accepted. PB5888E writes records 2 and 3; PB5888F moves 2 to
      *> REL-KEY and reads record 2, printing B[SECOND-REC] KEY[0002].
      *> The leg fails if the record's data-name or the group names make
      *> the two keys two items (COBOL1575) or the read differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5888E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb5888as.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  KA IS EXTERNAL AS "PB5888KEYS".
           05  GA.
               10  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB5888F".
           GOBACK.
       END PROGRAM PB5888E.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5888F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb5888as.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  KB IS EXTERNAL AS "PB5888KEYS".
           05  GB.
               10  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           READ EXT-REL INVALID KEY DISPLAY "NOREC".
           DISPLAY "B[" EXT-REC "] KEY[" REL-KEY "]".
           CLOSE EXT-REL.
           GOBACK.
       END PROGRAM PB5888F.
      *>--- test
      *> id: pb5888-external-relative-key-two-records-as-literal
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5888, review R1-1. §2023:13.18.22.4 GR5: "Literal-1, if
      *> specified, is the name of the file connector or record that is
      *> externalized to the operating environment." R1 is the record
      *> externalized as "A.B.C"; C is an item of ANOTHER record,
      *> externalized as "A.B". The two RELATIVE KEY items are therefore
      *> two external data items, not "the same corresponding storage"
      *> (§2023:14.8.4.2), and §2023:12.4.5.3 GR1h refuses the run
      *> unit (COBOL1575). A compiler that spells the record and item as
      *> one dotted name ("A.B.C" either way) accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5888G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb5888g.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS R1.
       DATA DIVISION.
       FILE SECTION.
       FD RLF IS EXTERNAL.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 R1 IS EXTERNAL AS "A.B.C" PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           CALL "PB5888H".
           GOBACK.
       END PROGRAM PB5888G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5888H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "pb5888g.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS C.
       DATA DIVISION.
       FILE SECTION.
       FD RLF IS EXTERNAL.
       01 RL-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 R2 IS EXTERNAL AS "A.B".
          05 C PIC 9(4).
       PROCEDURE DIVISION.
       P1.
           DISPLAY "B".
           GOBACK.
       END PROGRAM PB5888H.
      *>--- test
      *> id: pb6472-external-factory-organization-differs
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6472, the FACTORY arm - §2023:12.4.5.3 GR1: "all
      *> file control entries in the run unit that reference this file
      *> connector shall have" the same organization; §2023:9.1.5 GR1:
      *> "An external file connector may be referenced from any runtime
      *> element that describes that file connector". The program
      *> describes the external file EF as SEQUENTIAL and the FACTORY
      *> of class P6472F describes it as RELATIVE, so the second entry
      *> is refused, as it is between two programs.
      *> Fails if the compiler reads only the programs' entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6472B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6472F.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472b.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 P-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P6472F "PUTREC".
           OPEN OUTPUT EF.
           CLOSE EF.
           STOP RUN.
       END PROGRAM P6472B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6472F INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472b.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 F-REC PIC X(10).
       PROCEDURE DIVISION.
       METHOD-ID. PUTREC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "FACWROTE12" TO F-REC.
       END METHOD PUTREC.
       END FACTORY.
       END CLASS P6472F.
      *>--- test
      *> id: pb6472-external-object-organization-differs
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6472 - §2023:12.4.5.3 GR1: "all file control entries
      *> in the run unit that reference this file connector shall
      *> have" the same organization; §2023:9.1.5 GR1: "An external
      *> file connector may be referenced from any runtime element that
      *> describes that file connector", a class's OBJECT among them.
      *> The program describes the external file EF as SEQUENTIAL and
      *> the OBJECT of class P6472C describes it as RELATIVE, so the
      *> second entry is refused, as it is between two programs.
      *> conformance:oo_external_file_shared is the legal side.
      *> Fails if the compiler reads only the programs' entries.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6472A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P6472C.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472a.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 P-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE P6472C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P6472C "NEW" RETURNING T.
           OPEN OUTPUT EF.
           CLOSE EF.
           STOP RUN.
       END PROGRAM P6472A.

       IDENTIFICATION DIVISION.
       CLASS-ID. P6472C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "p6472a.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 O-REC PIC X(10).
       PROCEDURE DIVISION.
       METHOD-ID. PUTREC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "OBJWROTE12" TO O-REC.
       END METHOD PUTREC.
       END OBJECT.
       END CLASS P6472C.
      *>--- test
      *> id: pb6771-external-relative-key-other-name
      *> rules: [GR-12.4.5.3-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6771. §2023:14.8.4.2 (the relative key items "shall refer to the same corresponding storage") with §2023:13.18.22.4 GR1: RRN is the item at positions 1-4 of EXT-K that REL-KEY is in PB6771N3A, under another name, so
      *> the two keys are one external data item (the same record, the same characters) whatever each program calls it, and the
      *> program is accepted. PB6771N3A writes records 2 and 3; PB6771N3B moves 2 to its key and reads record 2, printing
      *> B[SECOND-REC] KEY[   2]. The leg fails if the name or the REDEFINES makes the keys two items (COBOL1575) or the read differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771N3A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771n3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB6771N3B".
           GOBACK.
       END PROGRAM PB6771N3A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771N3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771n3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  RRN PIC 9(4).
           05  FILLER  PIC X(4).
       01  KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO RRN.
           READ EXT-REL INVALID KEY
           DISPLAY "NOREC".
           MOVE RRN TO KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6771N3B.
      *>--- test
      *> id: pb6771-external-relative-key-other-width
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6771, the control of pb6771-external-relative-key-other-name: the two keys start at the same character of EXT-K,
      *> but REL-KEY is 4 characters wide in PB6771W3A and RRN 3 in PB6771W3B, two items of different storage, so the program is
      *> refused with COBOL1575 (the identity is record, offset and width, never a name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771W3A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771w3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  REL-KEY PIC 9(4).
           05  FILLER  PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-REL.
           MOVE 2 TO REL-KEY.
           MOVE "SECOND-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW2".
           MOVE 3 TO REL-KEY.
           MOVE "THIRD-REC" TO EXT-REC.
           WRITE EXT-REC INVALID KEY DISPLAY "BADW3".
           CLOSE EXT-REL.
           CALL "PB6771W3B".
           STOP RUN.
       END PROGRAM PB6771W3A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771W3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771w3.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  RRN PIC 9(3).
           05  FILLER  PIC X(5).
       01  KEY-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT EXT-REL.
           MOVE 2 TO RRN.
           READ EXT-REL INVALID KEY
           DISPLAY "NOREC".
           MOVE RRN TO KEY-E
           DISPLAY "B[" EXT-REC "] KEY[" KEY-E "]".
           CLOSE EXT-REL.
           EXIT PROGRAM.
       END PROGRAM PB6771W3B.
