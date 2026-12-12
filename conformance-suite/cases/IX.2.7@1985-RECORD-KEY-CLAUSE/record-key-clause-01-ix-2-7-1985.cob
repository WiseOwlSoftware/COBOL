      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_2_7_2
      *> rules: [1985-FMT-IX.2.7.2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.2.7.2 (THE RECORD KEY CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RKTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IX-FILE ASSIGN TO IXDISK
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS RANDOM
000900         RECORD KEY IS IX-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IX-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  IX-REC.
001500     05  IX-KEY  PIC X(4).
001600     05  IX-DATA PIC X(5).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT IX-FILE.
002000     MOVE "K001" TO IX-KEY.
002100     MOVE "HELLO" TO IX-DATA.
002200     WRITE IX-REC INVALID KEY DISPLAY "WRITE FAILED".
002300     CLOSE IX-FILE.
002400     OPEN INPUT IX-FILE.
002500     MOVE SPACES TO IX-REC.
002600     MOVE "K001" TO IX-KEY.
002700     READ IX-FILE INVALID KEY DISPLAY "NOT FOUND".
002800     DISPLAY IX-DATA.
002900     CLOSE IX-FILE.
003000     STOP RUN.
      *>--- test
      *> id: g85_f16_05
      *> rules: [1985-GR-IX.2.7.4-1]
      *> accept: [85]
      *>---
      *> §1985:IX.2.7.4 GR1 - the RECORD KEY clause names the prime
      *> record key, and its values must be unique among the records
      *> of the file. Records are written in random order through
      *> dynamic access; a second record with the prime key A001 must
      *> be refused (invalid key 22, item b of §1985:IX.1.3.4 GRL2.3)
      *> and must
      *> not replace or join the first. Sequential reading then
      *> returns the three records once each in prime key order
      *> (A001 ONE, B002 TWO, C003 THREE, then at end 10), and a
      *> random READ by the prime key finds B002. A leg fails if the
      *> duplicate is accepted (a fourth record or DUP in place of
      *> ONE), or the prime key does not select the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1605.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "g85f1605.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF
           LABEL RECORDS ARE STANDARD.
       01  IXREC.
           05 IX-KEY           PIC X(4).
           05 IX-DATA          PIC X(6).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       01  BR                  PIC X(3).
       01  NREC                PIC 9 VALUE 0.
       01  WKEY                PIC X(4).
       01  NREC-E PIC X.
       PROCEDURE DIVISION.
       MAIN-LOGIC SECTION.
       M-WRITE.
           OPEN OUTPUT IXF.
           MOVE "C003THREE" TO IXREC.
           PERFORM W-ONE.
           MOVE "A001ONE" TO IXREC.
           PERFORM W-ONE.
           MOVE "B002TWO" TO IXREC.
           PERFORM W-ONE.
           MOVE "A001DUP" TO IXREC.
           PERFORM W-ONE.
           CLOSE IXF.
       M-READ.
           OPEN INPUT IXF.
           PERFORM 4 TIMES
               READ IXF NEXT RECORD
                   AT END DISPLAY "AT END " FS
                   NOT AT END ADD 1 TO NREC
                       DISPLAY "SEQ " FS " " IXREC
               END-READ
           END-PERFORM.
           MOVE NREC TO NREC-E
           DISPLAY "RECORDS " NREC-E.
           MOVE "B002" TO IX-KEY.
           MOVE SPACES TO IX-DATA.
           READ IXF INVALID KEY DISPLAY "RAND IK " FS
               NOT INVALID KEY DISPLAY "RAND " FS " " IXREC
           END-READ.
           CLOSE IXF.
           EXIT PROGRAM.
       W-ONE.
      * The record area is not available after a successful WRITE
      * (§1985:IX.4.9.4 GR2), so the key is shown from a copy.
           MOVE IX-KEY TO WKEY.
           MOVE "NO" TO BR.
           WRITE IXREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-WRITE.
           DISPLAY "W " WKEY " " FS " " BR.
       END PROGRAM G85F1605.
      *>--- test
      *> id: g85_bf25_05
      *> rules: [1985-GR-IX.2.7.4-2]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      *> §1985:IX.2.7.4 GR2 - the prime record key presented when an
      *> indexed file is opened is the one it was created with.
      *  GR2: "The data description of data-name-1 as well as its
      *  relative location within a record must be the same as that
      *  used when the file was created." §1985:IX.4.4.4 GR8: a file
      *  attribute conflict makes the OPEN unsuccessful, and "The
      *  implementor defines which of the fixed file attributes are
      *  validated"; WiseOwl COBOL validates each key's position and
      *  length (docs/conformance/7/DOC-A.1-129.md), so a different
      *  prime key is status 39 (§1985:IX.1.3.4), and §1985:IX.4.4.4
      *  GR19 leaves the physical file unaffected.
      *  The file is created through IX-MAKE: key X(4) at character
      *  positions 3-6 of a 20-character record.
      *  S1  Create and write K001, K002, K003 in key order: 00 each.
      *  S2  IX-SAME names other data-names but describes the key the
      *      same way at the same place: OPEN 00, and a random READ of
      *      key K002 finds the record written with it.
      *  S3  IX-MOVED has the key X(4) at positions 1-4: 39.
      *  S4  IX-LONG has the key X(6) at positions 3-8: 39.
      *  S5  After the failed OPENs IX-MAKE reads K003 at random: 00.
      *  A leg fails if a matching key description is refused, a
      *  READ by key misses, or a moved or resized key is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2505.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-MAKE ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MK-KEY
               FILE STATUS IS MK-ST.
           SELECT IX-SAME ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SM-KEY
               FILE STATUS IS SM-ST.
           SELECT IX-MOVED ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MV-KEY
               FILE STATUS IS MV-ST.
           SELECT IX-LONG ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS LG-KEY
               FILE STATUS IS LG-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-MAKE.
       01  MK-REC.
           05 MK-PFX  PIC X(2).
           05 MK-KEY  PIC X(4).
           05 MK-DATA PIC X(14).
       FD  IX-SAME.
       01  SM-REC.
           05 SM-A    PIC X.
           05 SM-B    PIC X.
           05 SM-KEY  PIC X(4).
           05 SM-REST PIC X(14).
       FD  IX-MOVED.
       01  MV-REC.
           05 MV-KEY  PIC X(4).
           05 MV-REST PIC X(16).
       FD  IX-LONG.
       01  LG-REC.
           05 LG-PFX  PIC X(2).
           05 LG-KEY  PIC X(6).
           05 LG-REST PIC X(12).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  SM-ST PIC XX.
       01  MV-ST PIC XX.
       01  LG-ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-MAKE.
           MOVE "AA" TO MK-PFX.
           MOVE "K001" TO MK-KEY.
           MOVE "ONE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           DISPLAY "S1-W1=" MK-ST.
           MOVE "BB" TO MK-PFX.
           MOVE "K002" TO MK-KEY.
           MOVE "TWO" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           DISPLAY "S1-W2=" MK-ST.
           MOVE "CC" TO MK-PFX.
           MOVE "K003" TO MK-KEY.
           MOVE "THREE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W3-INVALID".
           DISPLAY "S1-W3=" MK-ST.
           CLOSE IX-MAKE.
           OPEN INPUT IX-SAME.
           DISPLAY "S2-OPEN=" SM-ST.
           MOVE "K002" TO SM-KEY.
           READ IX-SAME INVALID KEY DISPLAY "S2-INVALID".
           DISPLAY "S2-READ=" SM-ST " [" SM-REC "]".
           CLOSE IX-SAME.
           OPEN INPUT IX-MOVED.
           DISPLAY "S3-MOVED=" MV-ST.
           IF MV-ST = "00"
               CLOSE IX-MOVED.
           OPEN INPUT IX-LONG.
           DISPLAY "S4-LONG=" LG-ST.
           IF LG-ST = "00"
               CLOSE IX-LONG.
           OPEN INPUT IX-MAKE.
           DISPLAY "S5-OPEN=" MK-ST.
           MOVE "K003" TO MK-KEY.
           READ IX-MAKE INVALID KEY DISPLAY "S5-INVALID".
           DISPLAY "S5-READ=" MK-ST " [" MK-REC "]".
           CLOSE IX-MAKE.
           STOP RUN.
      *>--- test
      *> id: g85_bf25_05-use-85
      *> rules: [1985-GR-IX.2.7.4-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.2.7.4 GR2: "The data description of data-name-1 as
      *> well as its relative location within a record must be the same
      *> as that used when the file was created." The file is created
      *> with the prime key at positions 3-6; a second file-name that
      *> describes the key the same way at the same place opens (00)
      *> and a random READ finds the record written with that key. What
      *> an OPEN does with a differing key is the implementor's to
      *> validate (§1985:IX.4.4.4 GR8, status 39), so the test pins no
      *> refusal. No status is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688805.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-MAKE ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS MK-KEY
               FILE STATUS IS MK-ST.
           SELECT IX-SAME ASSIGN TO "g85bf2505.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS SM-KEY
               FILE STATUS IS SM-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-MAKE.
       01  MK-REC.
           05 MK-PFX  PIC X(2).
           05 MK-KEY  PIC X(4).
           05 MK-DATA PIC X(14).
       FD  IX-SAME.
       01  SM-REC.
           05 SM-A    PIC X.
           05 SM-B    PIC X.
           05 SM-KEY  PIC X(4).
           05 SM-REST PIC X(14).
       WORKING-STORAGE SECTION.
       01  MK-ST PIC XX.
       01  SM-ST PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-MAKE.
           MOVE "AA" TO MK-PFX.
           MOVE "K001" TO MK-KEY.
           MOVE "ONE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W1-INVALID".
           DISPLAY "S1-W1=" MK-ST.
           MOVE "BB" TO MK-PFX.
           MOVE "K002" TO MK-KEY.
           MOVE "TWO" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W2-INVALID".
           DISPLAY "S1-W2=" MK-ST.
           MOVE "CC" TO MK-PFX.
           MOVE "K003" TO MK-KEY.
           MOVE "THREE" TO MK-DATA.
           WRITE MK-REC INVALID KEY DISPLAY "S1-W3-INVALID".
           DISPLAY "S1-W3=" MK-ST.
           CLOSE IX-MAKE.
           OPEN INPUT IX-SAME.
           DISPLAY "S2-OPEN=" SM-ST.
           MOVE "K002" TO SM-KEY.
           READ IX-SAME INVALID KEY DISPLAY "S2-INVALID".
           DISPLAY "S2-READ=" SM-ST " [" SM-REC "]".
           CLOSE IX-SAME.
           OPEN INPUT IX-MAKE.
           DISPLAY "S3-OPEN=" MK-ST.
           MOVE "K003" TO MK-KEY.
           READ IX-MAKE INVALID KEY DISPLAY "S3-INVALID".
           DISPLAY "S3-READ=" MK-ST " [" MK-REC "]".
           CLOSE IX-MAKE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IX_2_7_3-1
      *> rules: [1985-SR-IX.2.7.3-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.2.7.3 SR1 (THE RECORD KEY CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RKQUAL.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IDX-FILE ASSIGN TO IDXFILE
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS RANDOM
000900         RECORD KEY IS IDX-KEY OF IDX-REC.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IDX-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  IDX-REC.
001500     05  IDX-KEY      PIC X(4).
001600     05  IDX-DATA     PIC X(5).
001700 WORKING-STORAGE SECTION.
001800 01  WS-REC.
001900     05  IDX-KEY      PIC X(4) VALUE "ZZZZ".
002000 PROCEDURE DIVISION.
002100 MAIN-PARA.
002200     OPEN OUTPUT IDX-FILE.
002300     MOVE "K001" TO IDX-KEY OF IDX-REC.
002400     MOVE "HELLO" TO IDX-DATA.
002500     WRITE IDX-REC INVALID KEY DISPLAY "WRITE FAILED".
002600     CLOSE IDX-FILE.
002700     OPEN INPUT IDX-FILE.
002800     MOVE "K001" TO IDX-KEY OF IDX-REC.
002900     READ IDX-FILE INVALID KEY DISPLAY "READ FAILED".
003000     DISPLAY IDX-DATA.
003100     DISPLAY IDX-KEY OF WS-REC.
003200     CLOSE IDX-FILE.
003300     STOP RUN.
      *>--- test
      *> id: pb5566-record-key-ambiguous
      *> rules: [1985-SR-IX.2.7.3-1]
      *>---
      *> kb/Work PB5566. §1985:IX.2.7.3 SR1 (cite.py: OK): "Data-name-1
      *> may be qualified." §1985:IV.4.3.8.1 SR3 requires qualification
      *> for each user-defined name explicitly referenced, and
      *> §2023:8.4.2.2.3 SR1 (cite.py: OK) requires that "uniqueness
      *> shall be established through a sequence of qualifiers". K is
      *> declared in the file's record and again in working storage, so
      *> the unqualified RECORD KEY K names two items. The key's
      *> SR2 (the key lies in the file's record) is a constraint on the
      *> item, not a way to pick between two. A refusal at every
      *> edition: a compiler that quietly takes the record's K fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5566A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5566A.dat" ORGANIZATION INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 K PIC XX.
       WORKING-STORAGE SECTION.
       01  K PIC XX.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT F.
           CLOSE F.
           DISPLAY "RK"
           STOP RUN.
      *>--- test
      *> id: g85_bf21_09
      *> rules: [1985-SR-IX.2.7.3-1, 1985-GR-IX.2.7.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.2.7.3 SR1 - data-name-1 of the RECORD KEY clause may
      *> be qualified: R-KEY is also declared in WORKING-STORAGE, so
      *> RECORD KEY IS R-KEY OF REC-A names the record's item; the
      *> working-storage R-KEY holds "9999", so a key bound to it makes
      *> every WRITE after the first a duplicate ("W" lines) and the
      *> keyed READs fail.
      *> §1985:IX.2.7.4 GR3 - the key is described only in REC-A; the
      *> same character positions in REC-B (B-ID) are implicitly the
      *> prime key for REC-B: records written through REC-B are keyed by
      *> B-ID (the "RD" and "SEQ" lines), and a REC-B write repeating an
      *> existing B-ID is a duplicate prime key (status 22).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2109.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-F ASSIGN TO "BF2109.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY OF REC-A
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-F.
       01  REC-A.
           05  R-KEY            PIC X(4).
           05  R-DATA           PIC X(6).
       01  REC-B.
           05  B-ID             PIC X(4).
           05  B-TXT            PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS                PIC XX.
       01  WS-AREA.
           05  R-KEY            PIC X(4) VALUE "9999".
       01  WS-EOF               PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IDX-F.
           MOVE "0003" TO R-KEY OF REC-A.
           MOVE "A-WROT" TO R-DATA.
           WRITE REC-A INVALID KEY DISPLAY "W3 INVALID".
           DISPLAY "W 0003 " WS-FS.
           MOVE "0001" TO B-ID.
           MOVE "B-WROT" TO B-TXT.
           WRITE REC-B INVALID KEY DISPLAY "W1 INVALID".
           DISPLAY "W 0001 " WS-FS.
           MOVE "0002" TO B-ID.
           MOVE "B-TWO" TO B-TXT.
           WRITE REC-B INVALID KEY DISPLAY "W2 INVALID".
           DISPLAY "W 0002 " WS-FS.
           MOVE "0001" TO B-ID.
           MOVE "B-DUP" TO B-TXT.
           WRITE REC-B INVALID KEY DISPLAY "W1 DUP INVALID " WS-FS.
           CLOSE IDX-F.
           OPEN INPUT IDX-F.
           MOVE "0002" TO R-KEY OF REC-A.
           READ IDX-F INVALID KEY DISPLAY "RD 0002 INVALID".
           DISPLAY "RD 0002 [" B-TXT "]".
           MOVE "0001" TO R-KEY OF REC-A.
           READ IDX-F INVALID KEY DISPLAY "RD 0001 INVALID".
           DISPLAY "RD 0001 [" R-DATA "]".
           CLOSE IDX-F.
           OPEN INPUT IDX-F.
           PERFORM READ-SEQ UNTIL WS-EOF = "Y".
           CLOSE IDX-F.
           DISPLAY "WS R-KEY " R-KEY OF WS-AREA.
           EXIT PROGRAM.
       READ-SEQ.
           READ IDX-F NEXT
               AT END
                   MOVE "Y" TO WS-EOF
                   DISPLAY "SEQ END"
               NOT AT END
                   DISPLAY "SEQ " B-ID " [" B-TXT "]"
           END-READ.
       END PROGRAM G85BF2109.
      *>--- test
      *> id: 1985-SR-IX_2_7_3-2
      *> rules: [1985-SR-IX.2.7.3-2]
      *> portable: unverified
      *>---
      *> §1985:IX.2.7.3 SR2 (THE RECORD KEY CLAUSE). A refusal: the rule
      *> forbids line 9 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0863 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RKTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IFILE ASSIGN TO DISK1
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS SEQUENTIAL
000900         RECORD KEY IS REC-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IFILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  IREC.
001500     05  REC-KEY  PIC 9(5).
001600     05  REC-DATA PIC X(20).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     DISPLAY "DONE".
002000     STOP RUN.
      *>--- test
      *> id: pb5361-record-key-sum-counter-85
      *> rules: [1985-SR-IX.2.7.3-2]
      *>---
      *> kb/Work PB5361. §1985:IX.2.7.3 SR2 (cite.py: OK): "Data-name-1
      *> must reference a data item of the category alphanumeric within
      *> a record description entry associated with the file-name to
      *> which the RECORD KEY clause is subordinate." At COBOL-85 a sum
      *> counter is a data-name wherever it is written (§1985:XIII.3.9.3
      *> SR10d), so RECORD KEY IS KTOT names the counter, which lies in
      *> no record of PFILE and is numeric: SR2 is the rule it breaks.
      *> The refusal must name that 1985 rule, never the 2023 section
      *> rule (§2023:13.8.6.2.3) COBOL-85 does not have. A refusal at
      *> 85: a compiler that accepts it fails, and one that cites a 2023
      *> clause fails the expect text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5361C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "pb5361c.txt".
           SELECT PFILE ASSIGN TO "pb5361cp.txt" ORGANIZATION INDEXED
               ACCESS MODE SEQUENTIAL RECORD KEY IS KTOT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE REPORT IS RPT.
       FD  PFILE.
       01  PREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-V PIC 9 VALUE 2.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9 SOURCE W-V.
       01  CFG TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KTOT COLUMN 1 PIC 9(3) SUM W-V.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-IX_2_7_3-3
      *> rules: [1985-SR-IX.2.7.3-3, 2002-SR-12.3.4.12.2-3]
      *> portable: unverified
      *>---
      *> §1985:IX.2.7.3 SR3 (THE RECORD KEY CLAUSE). A refusal: Data-name-1
      *> must not reference a group item that contains a variable
      *> occurrence data item, and line 9 below names the group IG, which
      *> holds an OCCURS DEPENDING ON table. WiseOwl refuses it at 85
      *> and 2002 with COBOL0863 (kb/Work PB5445); a compiler that accepts
      *> it fails. COBOL-2002 states the same refusal as §2002:12.3.4.12.2 SR3:
      *> a group holding a variable-table OCCURS is a variable-length data
      *> item (§2002:13.16.36.3 GR8). 2014 and 2023 narrow that term, so
      *> the program translates there.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RKODO.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IXF ASSIGN TO "RKODO.DAT"
000700         ORGANIZATION IS INDEXED
000800         ACCESS MODE IS DYNAMIC
000900           RECORD KEY IS IG.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  IXF.
001300 01  IXR.
001400     05  IK PIC X(3).
001500     05  IA PIC X(2).
001600     05  IG.
001700         10  IGN PIC 9.
001800         10  IGT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON IGN.
001900 PROCEDURE DIVISION.
002000 MAIN-PARA.
002100     OPEN OUTPUT IXF.
002200     CLOSE IXF.
002300     DISPLAY "DONE".
002400     STOP RUN.
      *>--- test
      *> id: pb5731_indexed_key_format3_odo_minimum_at_maximum
      *> rules: [1985-SR-IX.2.7.3-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5731, review R1-1. §1985:IX.2.7.3 SR4 (cite.py OK: "where
      *> x equals the minimum record size specified for the file") reads the
      *> file's minimum record size, and §1985:VII.3.8.4 GR15 sizes a format
      *> 3 record at the MAXIMUM of its variable length items: R1 = 1 + 5 = 6
      *> characters, R2 = 7, so x = 6 and the key RK at positions 3 to 4
      *> is within it. Written RA=AB RK=KE RC=XYZ, read back by key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5731IK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  IX RECORD CONTAINS 6 TO 7 CHARACTERS.
       01  R1.
           05  RN PIC 9.
           05  RT PIC X OCCURS 1 TO 5 TIMES DEPENDING ON RN.
       01  R2.
           05  RA PIC XX.
           05  RK PIC XX.
           05  RC PIC XXX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           MOVE "ABKEXYZ" TO R2.
           WRITE R2 INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IX.
           OPEN INPUT IX.
           MOVE "KE" TO RK.
           READ IX INVALID KEY DISPLAY "READ FAILED".
           DISPLAY RA RK RC.
           CLOSE IX.
           STOP RUN.
      *>--- test
      *> id: pb6682_prime_key_past_record_contains_minimum
      *> rules: [1985-SR-IX.2.7.3-4]
      *>---
      *> kb/Work PB6682. §1985:IX.2.7.3 SR4 (cite.py OK): "If the indexed file
      *> contains variable length records, the prime record key must be
      *> contained within the first x character positions of the record,
      *> where x equals the minimum record size specified for the file."
      *> §1985:VII.3.8.4 GR14 (cite.py OK): for format 3 "integer-4 and
      *> integer-5 refer to the minimum number of characters in the smallest
      *> size data record and the maximum number of characters in the
      *> largest size data record", so x is integer-4 = 6 and the key K2 at
      *> positions 7 to 10 of R2 is past it: a WRITE of R1 with N = 1 is 6
      *> characters, holds no K2 and would be lost to a READ by its key.
      *> Refused with COBOL0863 at every edition (the 2023 arm, 12.4.5.12.3
      *> SR4, reads the same integer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6682KP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO IXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K2.
       DATA DIVISION.
       FILE SECTION.
       FD  IX RECORD CONTAINS 6 TO 14 CHARACTERS.
       01  R1.
           05  K1 PIC X(4).
           05  N  PIC 9.
           05  T  PIC X OCCURS 1 TO 9 TIMES DEPENDING ON N.
       01  R2.
           05  FILLER PIC XX.
           05  K3 PIC X(4).
           05  K2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           CLOSE IX.
           STOP RUN.
