      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4770-foreign-run-ended-by-section-in-file-control
      *> rules: [FMT-12.4.5.1]
      *> portable: unverified
      *>---
      *> kb/Work PB4770.  ASIGN is no clause of a file control entry and the header MAIN SECTION ends the run it opens: the run is named
      *> (COBOL1970 at ASIGN), not left to the generic report at SECTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4770B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASIGN MAIN SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4236_assign_clause_forms
      *> rules: [FMT-12.4.5.1, 1985-FMT-VII.2.4.2, 1985-GR-VIII.2.3.4-5, 1985-GR-IX.2.3.4-6, 1985-FMT-IX.2.4.2]
      *> accept: [85]
      *>---
      *> ISO §2023:12.4.5.1 General formats - the ASSIGN clause is printed with
      *>   NO bracket around it in all four formats, and the figure notes
      *>   say "every stacked group is a plain brace (exactly one) or a
      *>   plain bracket (zero or one)", so every SELECT entry specifies
      *>   one. The complement is the point of this witness: an entry
      *>   that DOES write the clause is read as written wherever the
      *>   clause stands (§2023:12.4.5.2 SR1: any order after SELECT) and
      *>   with the optional word TO omitted (TO is not underlined).
      *>   cite.py --check 12.4.5.1 "every stacked group is a plain
      *>   brace (exactly one) or a plain bracket (zero or one)"
      *>   -> OK  §2023:12.4.5.1  (General formats)
      *> F-SQ is Format 3, ASSIGN after ORGANIZATION with TO omitted.
      *> F-RL is Format 2, ASSIGN in the middle of its clauses.
      *> SRT is Format 4 (the sort-merge file of an SD): SELECT and
      *> ASSIGN alone.
      *> Each file is bound to the name its own ASSIGN clause wrote, so a
      *> record written and read back arrives intact, and the sort
      *> returns the three released keys in ascending order:
      *>   SQ=SEQ01  record written to F-SQ and read back.
      *>   RL=REL01  record written to F-RL and read back.
      *>   SORT=A SORT=B SORT=C  keys released C, A, B, returned A, B, C.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P4236A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SQ ORGANIZATION IS SEQUENTIAL
               ASSIGN "P4236A.DAT".
           SELECT F-RL ACCESS MODE IS SEQUENTIAL
               ASSIGN TO "P4236A.REL"
               ORGANIZATION IS RELATIVE.
           SELECT SRT ASSIGN TO "P4236A.SRT".
       DATA DIVISION.
       FILE SECTION.
       FD F-SQ.
       01 SQ-REC PIC X(5).
       FD F-RL.
       01 RL-REC PIC X(5).
       SD SRT.
       01 SRT-REC.
          05 SRT-KEY PIC X.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F-SQ.
           MOVE "SEQ01" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE F-SQ.
           OPEN INPUT F-SQ.
           READ F-SQ AT END MOVE "EOF" TO SQ-REC END-READ.
           DISPLAY "SQ=" SQ-REC.
           CLOSE F-SQ.
           OPEN OUTPUT F-RL.
           MOVE "REL01" TO RL-REC.
           WRITE RL-REC INVALID KEY CONTINUE END-WRITE
           .
           CLOSE F-RL.
           OPEN INPUT F-RL.
           READ F-RL AT END MOVE "EOF" TO RL-REC END-READ.
           DISPLAY "RL=" RL-REC.
           CLOSE F-RL.
           SORT SRT ON ASCENDING KEY SRT-KEY
               INPUT PROCEDURE IS SORT-IN
               OUTPUT PROCEDURE IS SORT-OUT.
           EXIT PROGRAM.
       SORT-IN SECTION.
       SI-1.
           MOVE "C" TO SRT-KEY.
           RELEASE SRT-REC.
           MOVE "A" TO SRT-KEY.
           RELEASE SRT-REC.
           MOVE "B" TO SRT-KEY.
           RELEASE SRT-REC.
       SORT-OUT SECTION.
       SO-1.
           RETURN SRT AT END GO TO SO-X END-RETURN.
           DISPLAY "SORT=" SRT-KEY.
           GO TO SO-1.
       SO-X.
           EXIT.
       END PROGRAM P4236A.
      *>--- test
      *> id: pb3212-external-fd-key-positions-differ
      *> rules: [GR-12.4.5.3-1]
      *>---
      *> kb/Work PB3212 review R1-1 (b). ISO 2023 14.8.4.2: the relative
      *> key data items of an external file connector "shall refer to
      *> the same corresponding storage in each runtime element for
      *> which the file connector is used" (12.4.5.3 GR1 h: "The same
      *> specification of the RELATIVE KEY clause").  Both programs name
      *> RK of the EXTERNAL file KEYS-FILE's record, but PB3212P puts it
      *> at character positions 1-4 and PB3212Q at 7-10 of the one shared
      *> record area, so they are not the same corresponding item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEYS-FILE ASSIGN TO "pb3212pk.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO "pb3212pr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD KEYS-FILE IS EXTERNAL.
       01 KEYS-REC.
          05 RK PIC 9(4).
          05 FILLER PIC X(6).
       FD REL-FILE IS EXTERNAL.
       01 REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB3212Q".
           STOP RUN.
       END PROGRAM PB3212P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEYS-FILE ASSIGN TO "pb3212pk.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO "pb3212pr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD KEYS-FILE IS EXTERNAL.
       01 KEYS-REC.
          05 FILLER PIC X(6).
          05 RK PIC 9(4).
       FD REL-FILE IS EXTERNAL.
       01 REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           EXIT PROGRAM.
       END PROGRAM PB3212Q.
      *>--- test
      *> id: pb3212-nonexternal-fd-relative-key
      *> rules: [GR-12.4.5.3-1]
      *>---
      *> kb/Work PB3212 review R1-1 (a). ISO 2023 14.8.4.2: "For each
      *> external file connector, the file status, linage and relative
      *> key data items shall be external data items" (12.4.5.3 GR1 h).
      *> KEYS-FILE has no EXTERNAL clause, so 13.18.22.4 GR4 b) does not
      *> make its record's RK external, and RK cannot be the RELATIVE KEY
      *> of the EXTERNAL file REL-FILE.  The legal side, the same program
      *> with FD KEYS-FILE IS EXTERNAL, is
      *> conformance:pb3212-external-fd-item-relative-key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3212N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEYS-FILE ASSIGN TO "pb3212nk.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT REL-FILE ASSIGN TO "pb3212nr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD KEYS-FILE.
       01 KEYS-REC.
          05 RK PIC 9(4).
          05 FILLER PIC X(6).
       FD REL-FILE IS EXTERNAL.
       01 REL-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
      *>--- test
      *> id: pb5069-external-access-mode-differs
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5069 - 1985:VIII.2.4.4 GR8: "every file control entry in the run unit which is associated with that file
      *> connector must specify the same access mode" (2002:12.3.4.3 GR1 f), 2023:12.4.5.3 GR1 f)). PB5069D says RANDOM
      *> where PB5069C says DYNAMIC. conformance:pb5069_external_entries_agree is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5069D".
           STOP RUN.
       END PROGRAM PB5069C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM PB5069D.
      *>--- test
      *> id: pb5069-external-padding-differs
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5069 - 1985:VII.2.7.4 GR6: "all PADDING CHARACTER clauses in the run unit which are associated with that
      *> file connector must have the same specifications" (2002:12.3.4.3 GR1 h)). PB5069H pads with "*", PB5069I with
      *> "#". conformance:pb5069_external_padding_agrees is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               PADDING CHARACTER IS "*".
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB5069I".
           STOP RUN.
       END PROGRAM PB5069H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               PADDING CHARACTER IS "#".
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           EXIT PROGRAM.
       END PROGRAM PB5069I.
      *>--- test
      *> id: pb5069-external-padding-not-external
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5069 - 1985:VII.2.7.4 GR6: "If data-name-1 is specified, it must reference an external data item."
      *> (2002:12.3.4.3 GR1 h)). WS-PAD has no EXTERNAL clause. conformance:pb5069_external_padding_agrees is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               PADDING CHARACTER IS WS-PAD.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-PAD PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5069-external-relative-key-not-external
      *> rules: [GR-12.4.5.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5069 - 1985:VIII.2.4.4 GR8: "data-name-1 must reference an external data item" when the file connector
      *> is external (2002:12.3.4.3 GR1 i), 2023:12.4.5.3 GR1 h)). REL-KEY belongs to KEY-AREA, a record with no EXTERNAL
      *> clause. conformance:pb5069_external_entries_agree is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  KEY-AREA.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5069_external_entries_agree
      *> rules: [GR-12.4.5.3-1]
      *> accept: [85, 2002, 2014, 2023]
      *> main: yes
      *>---
      *> kb/Work PB5069 - every edition requires the file control entries of the run unit that describe one external
      *> file connector to agree, and the RELATIVE KEY item to be the same external data item (1985:VIII.2.3.4 GR1,
      *> 1985:VIII.2.4.4 GR8; 2002:12.3.4.3 GR1; 2023:12.4.5.3 GR1). Both programs here write identical entries,
      *> whose RELATIVE KEY is an item of one EXTERNAL record, so the group compiles and runs: A, then B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A".
           CALL "PB5069B".
           STOP RUN.
       END PROGRAM PB5069A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5069B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO "PB5069X.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-KEYS IS EXTERNAL.
           05  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "B".
           EXIT PROGRAM.
       END PROGRAM PB5069B.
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
