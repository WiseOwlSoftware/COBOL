      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb336_optional_absent_read_46_85-use-85
      *> rules: [1985-GR-VIII.4.5.4-3]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of the relative leg (3) of pb336_optional_absent_read_46_85. §1985:VIII.4.5.4 GR3: "The
      *> execution of the READ statement causes the value of the I-O status associated with file-name-1 to be updated." The OPEN of
      *> the absent OPTIONAL file RLA answers 05, the first READ NEXT 10 (its AT END phrase runs, no USE procedure), and the READ
      *> after it 46, the one critical status of the run, shown by the USE procedure of RLA, which ends the run unit with STOP RUN
      *> (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> ISO 14.9.30.4 GR21 first sentence -- "For a sequential READ statement, if the
      *> previous READ or START statement for the file connector was unsuccessful, then
      *> the READ statement is unsuccessful and the I-O status is set to '46'" -- against
      *> 9.1.13.4 item 1 c), which scopes '10' to a sequential READ "attempted FOR THE
      *> FIRST TIME on a file described as optional and the physical file is not present".
      *> The '10' arm is itself an unsuccessful READ, so GR21 governs every READ after it.
      *> kb/Work PB336. This is the 1985 twin of tests/conformance/2023/pb336_optional_
      *> absent_read_46.cob: the rule is version-invariant (no edition marker on 14.9.30.4
      *> GR21, on 9.1.13.4 or on 9.1.13.5, and Annex E lists no change to any of them), and
      *> the runtime connectors carry no edition gating, so the OLDEST supported edition is
      *> where a regression would show first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB33685U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQA ASSIGN TO "pb33685a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SQP ASSIGN TO "pb33685p.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PS.
           SELECT OPTIONAL RLA ASSIGN TO "pb33685r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS RS.
           SELECT OPTIONAL IXA ASSIGN TO "pb33685x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               FILE STATUS IS XS.
       DATA DIVISION.
       FILE SECTION.
       FD SQA.
       01 SQA-REC PIC X(10).
       FD SQP.
       01 SQP-REC PIC X(10).
       FD RLA.
       01 RLA-REC PIC X(10).
       FD IXA.
       01 IXA-REC.
          05 XK PIC X(4).
          05 FILLER PIC X(6).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 PS PIC XX.
       01 RS PIC XX.
       01 XS PIC XX.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       RLA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RLA.
       RLA-ERR-PARA.
           DISPLAY "REL-ABSENT R2=" RS
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN INPUT RLA
           DISPLAY "REL-ABSENT OPEN=" RS
           READ RLA NEXT AT END CONTINUE END-READ
           DISPLAY "REL-ABSENT R1=" RS
           READ RLA NEXT AT END CONTINUE END-READ
           DISPLAY "NOT REACHED"
           STOP RUN.
      *>--- test
      *> id: g85_bf29_02
      *> rules: [1985-GR-VIII.4.5.4-4, 1985-GR-VIII.4.5.4-13]
      *> accept: [85]
      *> portable: unverified
      *>---
      * §1985:VIII.4.5.4 GR4 - how the file position indicator picks the
      * record a format 1 READ makes available, every branch:
      *   c. set by OPEN (to 1, §1985:VIII.4.4.4 GR10) or START: the first
      *      record whose number is >= the indicator (N1 gets 2; N2 after
      *      START at 5 gets 5 itself, the "or equal");
      *   d. set by a READ: the first record whose number is > it (N3 gets 7
      *      after 5; N6 gets 5 after a random READ of 2, skipping 3 and 4);
      *   found but more significant digits than the RELATIVE KEY item: the
      *      at end of GR10 (N4: record 12 against DK PIC 9 -> 14);
      *   a. no valid next record (GR12, after N4): unsuccessful, status 46
      *      (§1985:VIII.1.3.4), the USE procedure runs, AT END does not (N5);
      *   none found: no next logical record, at end 10 (E2);
      *   b. optional input file not present: GR10, at end 10 (O1).
      * §1985:VIII.4.5.4 GR13 - READ ... NEXT on a DYNAMIC relative file
      * retrieves the next logical record (N1-N3, N6, E1).
      * A leg fails if a branch selects the wrong record or status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2902.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RW ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WK
               FILE STATUS IS FS-W.
           SELECT RX ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS DK
               FILE STATUS IS FS-D.
           SELECT RE ASSIGN TO "g85bf2902.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS EK
               FILE STATUS IS FS-E.
           SELECT OPTIONAL RO ASSIGN TO "g85bf2902n.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS OK
               FILE STATUS IS FS-O.
       DATA DIVISION.
       FILE SECTION.
       FD  RW.
       01  WREC PIC X(5).
       FD  RX.
       01  DREC PIC X(5).
       FD  RE.
       01  EREC PIC X(5).
       FD  RO.
       01  OREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WK   PIC 99.
       01  DK   PIC 9.
       01  EK   PIC 99.
       01  OK   PIC 99.
       01  FS-W PIC XX.
       01  FS-D PIC XX.
       01  FS-E PIC XX.
       01  FS-O PIC XX.
       01  DK-E PIC X.
       01  EK-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RX.
       RX-ERR-PARA.
           DISPLAY "USE RX " FS-D.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RW.
           MOVE 2 TO WK.
           MOVE "REC02" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W2 INVALID " FS-W.
           MOVE 5 TO WK.
           MOVE "REC05" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W5 INVALID " FS-W.
           MOVE 7 TO WK.
           MOVE "REC07" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W7 INVALID " FS-W.
           MOVE 12 TO WK.
           MOVE "REC12" TO WREC.
           WRITE WREC INVALID KEY
           DISPLAY "W12 INVALID " FS-W.
           CLOSE RW.
           OPEN INPUT RX.
           READ RX NEXT AT END
           DISPLAY "N1 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N1 " DREC " " FS-D " " DK-E.
           MOVE 5 TO DK.
           START RX KEY IS EQUAL TO DK
               INVALID KEY
               DISPLAY "ST INVALID " FS-D.
           READ RX NEXT AT END
           DISPLAY "N2 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N2 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N3 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N3 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N4 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N4 " DREC " " FS-D " " DK-E.
           READ RX NEXT AT END
           DISPLAY "N5 AT END " FS-D.
           DISPLAY "N5 " FS-D.
           CLOSE RX.
           OPEN INPUT RX.
           MOVE 2 TO DK.
           READ RX INVALID KEY
           DISPLAY "R1 INVALID " FS-D
               NOT INVALID KEY
               DISPLAY "R1 " DREC " " FS-D.
           READ RX NEXT AT END
           DISPLAY "N6 AT END " FS-D
               NOT AT END
               MOVE DK TO DK-E
               DISPLAY "N6 " DREC " " FS-D " " DK-E.
           CLOSE RX.
           OPEN INPUT RE.
           MOVE 12 TO EK.
           START RE KEY IS EQUAL TO EK
               INVALID KEY
               DISPLAY "SE INVALID " FS-E.
           READ RE NEXT AT END
           DISPLAY "E1 AT END " FS-E
               NOT AT END
               MOVE EK TO EK-E
               DISPLAY "E1 " EREC " " FS-E " " EK-E.
           READ RE NEXT AT END
           DISPLAY "E2 AT END " FS-E
               NOT AT END
               MOVE EK TO EK-E
               DISPLAY "E2 " EREC " " FS-E " " EK-E.
           CLOSE RE.
           OPEN INPUT RO.
           DISPLAY "O0 OPEN " FS-O.
           READ RO NEXT AT END
           DISPLAY "O1 AT END " FS-O
               NOT AT END
               DISPLAY "O1 READ " FS-O.
           CLOSE RO.
           EXIT PROGRAM.
       END PROGRAM G85BF2902.
      *>--- test
      *> id: g85_f24_01
      *> rules: [1985-GR-VIII.4.5.4-5]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR5 - a record is available to the object
      *> program before imperative-statement-2 (NOT AT END), before
      *> imperative-statement-4 (NOT INVALID KEY), and before the next
      *> statement when neither phrase is written. Each leg reads a
      *> different record, so a record area not yet filled (still
      *> holding the previous record) prints the wrong value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2401.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO G85F2401
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       77  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "AAAAA" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE 2 TO REL-KEY.
           MOVE "BBBBB" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE 3 TO REL-KEY.
           MOVE "CCCCC" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
      * Format 1, imperative-statement-2 present.
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "EOF1"
               NOT AT END DISPLAY "NAE " REL-REC
           END-READ.
      * Format 1, no imperative-statement-2: the next statement.
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "EOF2"
           END-READ.
           DISPLAY "NXT " REL-REC.
      * Format 2, imperative-statement-4 present.
           MOVE 3 TO REL-KEY.
           READ REL-FILE RECORD
               INVALID KEY DISPLAY "IK3"
               NOT INVALID KEY DISPLAY "NIK " REL-REC
           END-READ.
      * Format 2, no imperative-statement-4: the next statement.
           MOVE 1 TO REL-KEY.
           READ REL-FILE RECORD
               INVALID KEY DISPLAY "IK1"
           END-READ.
           DISPLAY "FOL " REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2401.
      *>--- test
      *> id: g85_f24_02
      *> rules: [1985-GR-VIII.4.5.4-6]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR6 - the file's two record descriptions
      *> share one record area, an implicit redefinition: after each
      *> READ the record is visible through BOTH record-names. The
      *> two descriptions are the same size, so no item lies beyond
      *> the current record (the rule's undefined leg is not used).
      *> A separate area per description prints spaces or stale data.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2402.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO G85F2402
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REC-A PIC X(8).
       01  REC-B.
           05  REC-B-1 PIC X(3).
           05  REC-B-2 PIC 9(5).
       WORKING-STORAGE SECTION.
       01  REC-B-2-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "XYZ12345" TO REC-A.
           WRITE REC-A INVALID KEY
           DISPLAY "WRITE FAIL".
           MOVE "PQR" TO REC-B-1.
           MOVE 678 TO REC-B-2.
           WRITE REC-B INVALID KEY
           DISPLAY "WRITE FAIL".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE AT END
           DISPLAY "EOF1".
           DISPLAY "B1 " REC-B-1.
           MOVE REC-B-2 TO REC-B-2-E
           DISPLAY "B2 " REC-B-2-E.
           READ REL-FILE AT END
           DISPLAY "EOF2".
           DISPLAY "A  " REC-A.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2402.
      *>--- test
      *> id: 1985-GR-VIII_4_5_4-7
      *> rules: [1985-GR-VIII.4.5.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR7 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO RELFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT NUM-FILE ASSIGN TO NUMFILE
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REC-A PIC X(10).
       01  REC-B.
           05  REC-B-1 PIC X(5).
           05  REC-B-2 PIC X(5).
       FD  NUM-FILE
           LABEL RECORDS ARE STANDARD.
       01  NUM-REC PIC 9(4).
       WORKING-STORAGE SECTION.
       01  WS-AREA.
           05  WS-1 PIC X(5).
           05  WS-2 PIC X(5).
       01  WS-NUM PIC 9(6).
       01  WS-NUM-E PIC ZZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE "HELLOWORLD" TO REC-A.
           WRITE REC-A
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE INTO WS-AREA
               AT END DISPLAY "EOF".
           DISPLAY WS-1.
           DISPLAY WS-2.
           CLOSE REL-FILE.
           OPEN OUTPUT NUM-FILE.
           MOVE 1234 TO NUM-REC.
           WRITE NUM-REC
               INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE NUM-FILE.
           OPEN INPUT NUM-FILE.
           MOVE ZERO TO WS-NUM.
           READ NUM-FILE INTO WS-NUM
               AT END DISPLAY "EOF".
           MOVE WS-NUM TO WS-NUM-E
           DISPLAY WS-NUM-E.
           CLOSE NUM-FILE.
           EXIT PROGRAM.
       END PROGRAM RDINTO.
      *>--- test
      *> id: g85_bf25_08
      *> rules: [1985-GR-VIII.4.5.4-8]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.5.4 GR8 - READ ... INTO on a relative file is the
      *> READ followed by a MOVE of the current record.
      *  GR8 a: the same READ without INTO; b: the current record is
      *  moved "according to the rules for the MOVE statement", its
      *  size by the RECORD clause; with RECORD IS VARYING "the
      *  implied move is a group move"; "The implied MOVE statement
      *  does not occur if the execution of the READ statement was
      *  unsuccessful"; subscripting of identifier-1 "is evaluated
      *  after the record has been read"; the record is available in
      *  both areas.
      *  A  R-X (random): record 2 is "ABCDE" (one 01 PIC X(5)); a
      *     format 2 READ INTO W-J8 PIC X(8) JUSTIFIED RIGHT is an
      *     elementary move (§1985:VI.5.6.4 GR1): "   ABCDE"; the
      *     record area still holds "ABCDE".
      *  B  R-X: record 7 does not exist: INVALID KEY, status 23
      *     (§1985:VIII.1.3.4), and no MOVE: W-KEEP keeps "KEEP".
      *  C  R-V (sequential): RECORD IS VARYING 1 TO 10 DEPENDING ON
      *     V-LEN, record "ABC" written with V-LEN 3. The READ sets
      *     V-LEN to 3 (§1985:VII.3.8.4 GR11, the RECORD clause the
      *     Relative I-O module adopts by §1985:VIII.3.2.4 GR5), those 3
      *     characters are
      *     the sender, and the group move ignores the receiver's
      *     editing (§1985:VI.6.19.4 GR5): W-ED PIC XXBXX gets "ABC  ".
      *  D  R-S (sequential): records "A3" and "B1" read INTO
      *     W-E (S-SEQ), S-SEQ being in the record and set to 2 before
      *     the first READ: W-E (3) = "A3", W-E (1) = "B1", W-E (2)
      *     keeps "..". The next READ is at end (10): W-KEEP is kept.
      *  A leg fails if the move is skipped, uses the wrong move
      *  kind or size, subscripts before the read, or moves on an
      *  unsuccessful READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2508.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-X ASSIGN TO "g85bf2508x.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS X-RK
               FILE STATUS IS X-ST.
           SELECT R-V ASSIGN TO "g85bf2508v.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS V-ST.
           SELECT R-S ASSIGN TO "g85bf2508s.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  R-X.
       01  X-REC PIC X(5).
       FD  R-V
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON V-LEN.
       01  V-REC PIC X(10).
       FD  R-S.
       01  S-REC.
           05 S-K   PIC X.
           05 S-SEQ PIC 9.
       WORKING-STORAGE SECTION.
       01  X-ST   PIC XX.
       01  V-ST   PIC XX.
       01  S-ST   PIC XX.
       01  X-RK   PIC 99.
       01  V-LEN  PIC 99.
       01  W-J8   PIC X(8) JUSTIFIED RIGHT.
       01  W-ED   PIC XXBXX.
       01  W-T.
           05 W-E PIC XX OCCURS 3 TIMES.
       01  W-KEEP PIC X(4).
       01  V-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT R-X.
           MOVE 2 TO X-RK.
           MOVE "ABCDE" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "A-W-INVALID".
           CLOSE R-X.
           MOVE ALL "." TO W-J8.
           MOVE "KEEP" TO W-KEEP.
           OPEN INPUT R-X.
           MOVE 2 TO X-RK.
           READ R-X INTO W-J8 INVALID KEY DISPLAY "A-INVALID".
           DISPLAY "A=" X-ST " [" W-J8 "] [" X-REC "]".
           MOVE 7 TO X-RK.
           READ R-X INTO W-KEEP INVALID KEY DISPLAY "B-INVALID".
           DISPLAY "B=" X-ST " [" W-KEEP "]".
           CLOSE R-X.
           OPEN OUTPUT R-V.
           MOVE 3 TO V-LEN.
           MOVE "ABC" TO V-REC.
           WRITE V-REC INVALID KEY DISPLAY "C-W-INVALID".
           CLOSE R-V.
           MOVE 0 TO V-LEN.
           MOVE ALL "." TO W-ED.
           OPEN INPUT R-V.
           READ R-V INTO W-ED AT END DISPLAY "C-END".
           MOVE V-LEN TO V-LEN-E
           DISPLAY "C=" V-ST " LEN=" V-LEN-E " [" W-ED "]".
           CLOSE R-V.
           OPEN OUTPUT R-S.
           MOVE "A3" TO S-REC.
           WRITE S-REC INVALID KEY DISPLAY "D-W1-INVALID".
           MOVE "B1" TO S-REC.
           WRITE S-REC INVALID KEY DISPLAY "D-W2-INVALID".
           CLOSE R-S.
           MOVE ALL "." TO W-T.
           OPEN INPUT R-S.
           MOVE 2 TO S-SEQ.
           READ R-S INTO W-E (S-SEQ) AT END DISPLAY "D1-END".
           READ R-S INTO W-E (S-SEQ) AT END DISPLAY "D2-END".
           DISPLAY "D=" S-ST " [" W-T "]".
           READ R-S INTO W-KEEP AT END DISPLAY "D-END=" S-ST.
           DISPLAY "D=[" W-KEEP "]".
           CLOSE R-S.
           EXIT PROGRAM.
       END PROGRAM G85BF2508.
      *>--- test
      *> id: 1985-SR-VIII_4_5_3-1
      *> rules: [1985-SR-VIII.4.5.3-1]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.3 SR1 (THE READ STATEMENT). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RDTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO RELFILE
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS SEQUENTIAL.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  REL-FILE.
001200 01  REL-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-REC PIC X(10).
001500 PROCEDURE DIVISION.
001600 MAIN-PARA.
001700     OPEN INPUT REL-FILE.
001800     READ REL-FILE INTO REL-REC
001900         AT END DISPLAY "EOF".
002000     CLOSE REL-FILE.
002100     STOP RUN.
      *>--- test
      *> id: g85_f21_08
      *> rules: [1985-SR-VIII.4.5.3-2]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.3 SR2 - "Format 1 must be used for all files in
      *> sequential access mode". A refusal: FX is a relative file in
      *> sequential access mode and the READ at line 33 is format 2
      *> (INVALID KEY), which the rule forbids; WiseOwl refuses it at 85
      *> with COBOL1720 there, and a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2108.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "G85F2108.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  FX
           LABEL RECORDS ARE STANDARD.
       01  FX-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT FX.
           READ FX RECORD
               INVALID KEY DISPLAY "INVALID"
           END-READ.
           CLOSE FX.
           STOP RUN.
      *>--- test
      *> id: g85_f21_03
      *> rules: [1985-SR-VIII.4.5.3-2, 1985-SR-VIII.4.5.3-4, 1985-GR-VIII.4.5.4-2]
      *> accept: [85]
      *>---
      *> One relative file, G85F2103.DAT, under three file-names, one
      *> for each access mode, opened one at a time.
      *> §1985:VIII.4.5.3 SR2 - "Format 1 must be used for all files in
      *> sequential access mode": REL-S (sequential access) is read
      *> only with format 1 (AT END), S1..S4.
      *> §1985:VIII.4.5.4 GR2 - "For files in sequential access mode,
      *> the NEXT phrase is optional and has no effect": S1 and S3 use
      *> NEXT, S2 and S4 do not; the records come back in relative
      *> record number order 1, 2, 3 and then the at end condition
      *> (status 10), as plain READs would give.
      *> §1985:VIII.4.5.3 SR4 - "Format 2 is used for files in random
      *> access mode or for files in dynamic access mode when records
      *> are to be retrieved randomly": REL-R (random) and REL-D
      *> (dynamic) are read with format 2 (INVALID KEY) and get the
      *> record the relative key names (R2, D3, D1), or the invalid
      *> key condition for a record that does not exist (R5, status
      *> 23).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2103.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-S ASSIGN TO "G85F2103.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT REL-R ASSIGN TO "G85F2103.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-STAT.
           SELECT REL-D ASSIGN TO "G85F2103.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-DK
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-S
           LABEL RECORDS ARE STANDARD.
       01  REL-S-REC PIC X(3).
       FD  REL-R
           LABEL RECORDS ARE STANDARD.
       01  REL-R-REC PIC X(3).
       FD  REL-D
           LABEL RECORDS ARE STANDARD.
       01  REL-D-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-RK PIC 9(4).
       01  WS-DK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT REL-S.
           MOVE "AAA" TO REL-S-REC.
           WRITE REL-S-REC INVALID KEY DISPLAY "W INVALID".
           MOVE "BBB" TO REL-S-REC.
           WRITE REL-S-REC INVALID KEY DISPLAY "W INVALID".
           MOVE "CCC" TO REL-S-REC.
           WRITE REL-S-REC INVALID KEY DISPLAY "W INVALID".
           CLOSE REL-S.
           OPEN INPUT REL-S.
           READ REL-S NEXT RECORD AT END DISPLAY "S1 AT END".
           DISPLAY "S1 " REL-S-REC " " WS-STAT.
           READ REL-S RECORD AT END DISPLAY "S2 AT END".
           DISPLAY "S2 " REL-S-REC " " WS-STAT.
           READ REL-S NEXT AT END DISPLAY "S3 AT END".
           DISPLAY "S3 " REL-S-REC " " WS-STAT.
           READ REL-S AT END DISPLAY "S4 AT END " WS-STAT.
           CLOSE REL-S.
           OPEN INPUT REL-R.
           MOVE 2 TO WS-RK.
           READ REL-R RECORD
               INVALID KEY DISPLAY "R2 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "R2 " REL-R-REC " " WS-STAT
           END-READ.
           MOVE 5 TO WS-RK.
           READ REL-R
               INVALID KEY DISPLAY "R5 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "R5 FOUND"
           END-READ.
           CLOSE REL-R.
           OPEN INPUT REL-D.
           MOVE 3 TO WS-DK.
           READ REL-D RECORD
               INVALID KEY DISPLAY "D3 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "D3 " REL-D-REC " " WS-STAT
           END-READ.
           MOVE 1 TO WS-DK.
           READ REL-D
               INVALID KEY DISPLAY "D1 INVALID " WS-STAT
               NOT INVALID KEY DISPLAY "D1 " REL-D-REC " " WS-STAT
           END-READ.
           CLOSE REL-D.
           EXIT PROGRAM.
       END PROGRAM G85F2103.
      *>--- test
      *> id: 1985-SR-VIII_4_5_3-3
      *> rules: [1985-SR-VIII.4.5.3-3]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.3 SR3 (THE READ STATEMENT). A refusal: "The NEXT
      *> phrase must be specified for files in dynamic access mode when
      *> records are to be retrieved sequentially." REL-FILE is a relative
      *> file in dynamic access mode, and the READ on line 41 writes AT END
      *> (format 1, the sequential retrieval) without NEXT: WiseOwl refuses
      *> it at 85 with COBOL7144 there. A compiler that accepts it fails.
      *> (kb/Work PB5102)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR1985VIII453N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "RELF"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "AAAA" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W1 ERR".
           MOVE 2 TO REL-KEY.
           MOVE "BBBB" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W2 ERR".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE RECORD AT END DISPLAY "EOF".
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5525-relative-not-at-end-85
      *> rules: [1985-SR-VIII.4.5.3-3]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.3 SR3 (THE READ STATEMENT). A refusal: "The NEXT
      *> phrase must be specified for files in dynamic access mode when
      *> records are to be retrieved sequentially." The 1985 READ prints
      *> NOT AT END, like AT END, in format 1 only (the sequential
      *> retrieval; format 2 carries INVALID KEY), so the READ of REL-FILE
      *> on line 50 writes NOT AT END alone for a dynamic-access file and
      *> omits NEXT: WiseOwl refuses it at 85 with COBOL7144 there. Its AT
      *> END twin is 1985-SR-VIII_4_5_3-3; a compiler that tested only AT
      *> END (or read the later editions' implied NEXT, §2023:14.9.30.3
      *> SR9) accepts this one and fails. The USE procedure keeps the READ
      *> clear of the rule that it write AT END or INVALID KEY without one,
      *> so COBOL7144 is its one refusal. (kb/Work PB5525)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5525RELNAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "PB5525RN"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       FILE-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       FILE-ERR-PARA.
           DISPLAY "FILE ERROR".
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "AAAA" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "W1 ERR".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           READ REL-FILE RECORD
               NOT AT END DISPLAY REL-REC.
           CLOSE REL-FILE.
           STOP RUN.
      *>--- test
      *> id: g85_f21_09
      *> rules: [1985-SR-VIII.4.5.3-4]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.5.3 SR4 - "Format 2 is used for files in random
      *> access mode". A refusal: FX is a relative file in random access
      *> mode and the READ at line 33 is format 1 (NEXT, AT END), which
      *> the rule excludes; WiseOwl refuses it at 85 with COBOL1720
      *> there, and a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2109.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "G85F2109.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS WS-RK
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  FX
           LABEL RECORDS ARE STANDARD.
       01  FX-REC PIC X(3).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT FX.
           READ FX NEXT RECORD
               AT END DISPLAY "AT END"
           END-READ.
           CLOSE FX.
           STOP RUN.
