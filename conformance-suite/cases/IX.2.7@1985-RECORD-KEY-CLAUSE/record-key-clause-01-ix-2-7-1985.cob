      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_2_7_2
      *> rules: [1985-FMT-IX.2.7.2]
      *> accept: [85]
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
003000     EXIT PROGRAM.
       END PROGRAM RKTEST.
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
           EXIT PROGRAM.
       END PROGRAM G85BF2505.
