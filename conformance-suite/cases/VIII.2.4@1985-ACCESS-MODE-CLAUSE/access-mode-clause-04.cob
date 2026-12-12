      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6771-external-relative-key-redefines-85
      *> rules: [1985-GR-VIII.2.4.4-8]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6771. §1985:VIII.2.4.4 GR8 (the RELATIVE KEY of each associated file control entry of an external file connector must
      *> reference "that same external data item in each case"), with §1985:II.6.2.2.2 ("References to an external object from
      *> different programs using separate descriptions of the object are always to the same object") and §1985:X.4.5.4 GR2 (the
      *> descriptions agree only in each record-name and the size): RRN is positions 1-4 of RD-K, the complete external record EXT-K described again by a REDEFINES, so
      *> the two keys are one external data item (the same record, the same characters) whatever each program calls it, and the
      *> program is accepted. PB6771R8A writes records 2 and 3; PB6771R8B moves 2 to its key and reads record 2, printing
      *> B[SECOND-REC] KEY[   2]. The leg fails if the name or the REDEFINES makes the keys two items (COBOL1575) or the read differs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R8A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r8.dat"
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
           CALL "PB6771R8B".
           EXIT PROGRAM.
       END PROGRAM PB6771R8A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6771R8B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-REL ASSIGN TO "pb6771r8.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RRN.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-REL IS EXTERNAL.
       01  EXT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  EXT-K IS EXTERNAL.
           05  FILLER  PIC X(8).
       01  RD-K REDEFINES EXT-K.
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
       END PROGRAM PB6771R8B.
      *>--- test
      *> id: 1985-SR-VIII_2_4_3-1
      *> rules: [1985-SR-VIII.2.4.3-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.4.3 SR1 (THE ACCESS MODE CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELDISK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS REL-KEY OF KEY-GROUP-A.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  KEY-GROUP-A.
           05  REL-KEY PIC 9(4).
       01  KEY-GROUP-B.
           05  REL-KEY PIC 9(4).
       01  REL-KEY-E1 PIC ZZZ9.
       01  REL-KEY-E2 PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "HELLO" TO REL-REC.
           WRITE REL-REC INVALID KEY
           DISPLAY "BAD KEY".
           CLOSE REL-FILE.
           MOVE 0 TO REL-KEY OF KEY-GROUP-A.
           MOVE 9 TO REL-KEY OF KEY-GROUP-B.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END
           DISPLAY "EOF".
           DISPLAY REL-REC.
           MOVE REL-KEY OF KEY-GROUP-A TO REL-KEY-E1
           DISPLAY REL-KEY-E1.
           MOVE REL-KEY OF KEY-GROUP-B TO REL-KEY-E2
           DISPLAY REL-KEY-E2.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM RELQUAL.
      *>--- test
      *> id: g85_f23_01
      *> rules: [1985-SR-VIII.2.4.3-1]
      *> accept: [85]
      *>---
      *> §1985:VIII.2.4.3 SR1 - the RELATIVE KEY phrase's data-name-1 is
      *> qualified (IN in the SELECT, OF in the procedure) and names one
      *> of two same-named items. §1985:VIII.2.4.4 GR7 makes that item
      *> the relative key; §1985:VIII.4.9.4 GR11b and §1985:VIII.4.5.4
      *> GR15 then place and fetch the record by the item of KEY-GROUP-A
      *> alone. KEY-GROUP-B's item holds 7 at the WRITE, 3 at READ R3 and
      *> 7 at READ R7. Fails if the qualified name is refused, or if
      *> KEY-GROUP-B's item is used: W3 would land at 7, R3 would be
      *> invalid (23) and R7 would read THREE with status 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2301.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO F2301REL
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS REL-KEY IN KEY-GROUP-A
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  KEY-GROUP-A.
           05  REL-KEY PIC 9(4).
       01  KEY-GROUP-B.
           05  REL-KEY PIC 9(4).
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 3 TO REL-KEY OF KEY-GROUP-A.
           MOVE 7 TO REL-KEY OF KEY-GROUP-B.
           MOVE "THREE" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W3 INVALID".
           DISPLAY "W3 " FS.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 3 TO REL-KEY OF KEY-GROUP-A.
           MOVE 3 TO REL-KEY OF KEY-GROUP-B.
           MOVE SPACES TO REL-REC.
           READ REL-FILE INVALID KEY DISPLAY "R3 INVALID".
           DISPLAY "R3 " FS " " REL-REC.
           MOVE 7 TO REL-KEY OF KEY-GROUP-A.
           MOVE 7 TO REL-KEY OF KEY-GROUP-B.
           READ REL-FILE INVALID KEY DISPLAY "R7 INVALID".
           DISPLAY "R7 " FS.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2301.
      *>--- test
      *> id: pb5627-relative-key-signed-85
      *> rules: [1985-SR-VIII.2.4.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. §1985:VIII.2.4.3 SR2 (cite.py: OK): data-name-1
      *> "must reference an unsigned integer data item whose description
      *> does not contain the PICTURE symbol 'P'". W-RK is signed, so the
      *> RELATIVE KEY clause is refused under the 1985 rule, not
      *> §2023:12.4.5.13.3 SR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5627d.txt"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS W-RK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  W-RK PIC S9(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb5801_relative_key_level66_85
      *> rules: [1985-SR-VIII.2.4.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5801. §1985:VIII.2.4.3 SR2: "Data-name-1 must reference
      *>   an unsigned integer data item whose description does not
      *>   contain the PICTURE symbol 'P'". K66 RENAMES the PIC 9(3) item
      *>   G-K and has its attributes (§1985:VI.5.11.4 GR2): legal.
      *> DERIVATION. The two WRITEs place THREE at record 3 and ONE at
      *>   record 1, the value of the relative key each time. A random
      *>   READ with K66 = 3 makes THREE available. §1985:VIII.4.5.4 GR14:
      *>   a format 1 READ "moves the relative record number of the
      *>   record made available to the relative key data item": the
      *>   sequential READs give 001 ONE, then 003 THREE, seen in G-K.
      *> Fails if the compiler ends with an exception (it did, kb/Work
      *>   PB5801), or the key is read from or stored into anywhere but
      *>   G-K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801RK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO P5801RK
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS K66.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(5).
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-K PIC 9(3).
       66  K66 RENAMES G-K.
       01  G-K-E PIC ZZ9.
       01  K66-E PIC ZZ9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE 3 TO K66.
           MOVE "THREE" TO R1.
           WRITE R1 INVALID KEY
           DISPLAY "INV 3".
           MOVE 1 TO G-K.
           MOVE "ONE" TO R1.
           WRITE R1 INVALID KEY
           DISPLAY "INV 1".
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 3 TO K66.
           READ F1 INVALID KEY
           DISPLAY "NF 3".
           DISPLAY "RANDOM " R1.
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 0 TO G-K.
           READ F1 NEXT RECORD AT END
           DISPLAY "EOF".
           MOVE G-K TO G-K-E
           DISPLAY "NEXT " G-K-E " " R1.
           READ F1 NEXT RECORD AT END
           DISPLAY "EOF".
           MOVE K66 TO K66-E
           DISPLAY "NEXT " K66-E " " R1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB5801RK.
      *>--- test
      *> id: pb5627-relative-key-in-record-85
      *> rules: [1985-SR-VIII.2.4.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5627. §1985:VIII.2.4.3 SR3 (cite.py: OK):
      *> "Data-name-1 must not be defined in a record description entry
      *> associated with that file-name." RL-RK lies inside RL-REC, the
      *> record of RLF, so the RELATIVE KEY clause is refused under the
      *> 1985 rule, not §2023:12.4.5.13.3 SR3. Fixed form: 85 defines no
      *> free form (kb/Work PB5754).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5627F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RLF ASSIGN TO "p699lki.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RL-RK.
       DATA DIVISION.
       FILE SECTION.
       FD RLF.
       01 RL-REC.
          05 RL-RK PIC 9(4).
          05 RL-FILLER PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RLF
           CLOSE RLF
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VIII_2_4_3-5
      *> rules: [1985-SR-VIII.2.4.3-5]
      *> portable: unverified
      *>---
      *> §1985:VIII.2.4.3 SR5 (THE ACCESS MODE CLAUSE). A refusal: the
      *> rule forbids line 20 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0862 there; a compiler that accepts it
      *> fails. Placed from written and run by the triage of the drafts
      *> that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RELSTART.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-KEY.
           OPEN INPUT REL-FILE.
           START REL-FILE INVALID KEY DISPLAY "NOT FOUND".
           CLOSE REL-FILE.
           STOP RUN.
