      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w73b_pb1194_mutation_open_mode_first
      *> rules: [GR-14.9.10.4-1, GR-14.9.35.4-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB1194 - a REWRITE or DELETE RECORD through a file
      *> connector that is not open in the I-O mode answers '49' even
      *> when ANOTHER connector holds a lock on the record it names.
      *> ISO 14.9.35.4 GR3: "If the open mode is some other value or
      *> the file is not open, the I-O status in the rewrite file
      *> connector is set to '49'"; 14.9.10.4 GR1 and 9.1.13.7 9) give
      *> DELETE RECORD the same '49'. A connector that is not open has
      *> no sharing mode in effect (9.1.15: the sharing mode applies
      *> "throughout the duration of this OPEN"), so GR11's record
      *> operation conflict cannot arise for it. For a connector open
      *> INPUT both GR3's '49' and GR11's '51' apply; 9.1.13.1 lets the
      *> implementor choose, and DOC-A.1-104 (2) tests the statement's
      *> rules in their own order, so GR3's '49' is placed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W73BPB1194.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "w73b_pb1194.idx" ORGANIZATION INDEXED
               ACCESS MODE RANDOM RECORD KEY IS KA
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS STA.
           SELECT FB ASSIGN TO "w73b_pb1194.idx" ORGANIZATION INDEXED
               ACCESS MODE RANDOM RECORD KEY IS KB
               SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC
               FILE STATUS IS STB.
           SELECT RA ASSIGN TO "w73b_pb1194.rel" ORGANIZATION RELATIVE
               ACCESS MODE RANDOM RELATIVE KEY IS RKA
               SHARING WITH ALL OTHER LOCK MODE IS MANUAL
               FILE STATUS IS STRA.
           SELECT RB ASSIGN TO "w73b_pb1194.rel" ORGANIZATION RELATIVE
               ACCESS MODE RANDOM RELATIVE KEY IS RKB
               SHARING WITH ALL OTHER LOCK MODE IS AUTOMATIC
               FILE STATUS IS STRB.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 RECA.
          05 KA PIC X(4).
          05 DA PIC X(6).
       FD FB.
       01 RECB.
          05 KB PIC X(4).
          05 DB PIC X(6).
       FD RA.
       01 RRECA PIC X(10).
       FD RB.
       01 RRECB PIC X(10).
       WORKING-STORAGE SECTION.
       01 STA  PIC XX.
       01 STB  PIC XX.
       01 STRA PIC XX.
       01 STRB PIC XX.
       01 RKA  PIC 9(4).
       01 RKB  PIC 9(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT FB.
           MOVE "K001" TO KB. MOVE "ORIG" TO DB.
           WRITE RECB.
           CLOSE FB.
      *> FB reads K001 under AUTOMATIC locking, so K001 is locked by FB.
           OPEN I-O FB.
           MOVE "K001" TO KB.
           READ FB.
           DISPLAY "IDX-READ-LOCKS=" STB.
      *> FA is not open: GR3's '49', not GR11's '51'.
           MOVE "K001" TO KA. MOVE "NEWA" TO DA.
           REWRITE RECA.
           DISPLAY "IDX-REWRITE-NOT-OPEN=" STA.
           DELETE FA.
           DISPLAY "IDX-DELETE-NOT-OPEN=" STA.
      *> FA is open INPUT: '49' and '51' both apply; '49' is placed.
           OPEN INPUT FA.
           DISPLAY "IDX-OPEN-INPUT=" STA.
           MOVE "K001" TO KA.
           REWRITE RECA.
           DISPLAY "IDX-REWRITE-INPUT=" STA.
           DELETE FA.
           DISPLAY "IDX-DELETE-INPUT=" STA.
           CLOSE FA.
      *> Once FA is open I-O, the lock FB holds is FA's conflict: '51'.
           OPEN I-O FA.
           MOVE "K001" TO KA. MOVE "NEWA" TO DA.
           REWRITE RECA.
           DISPLAY "IDX-REWRITE-I-O=" STA.
           CLOSE FA.
           CLOSE FB.
      *> The relative organization, the same rule.
           OPEN OUTPUT RB.
           MOVE 1 TO RKB. MOVE "REL-ORIG" TO RRECB.
           WRITE RRECB.
           CLOSE RB.
           OPEN I-O RB.
           MOVE 1 TO RKB.
           READ RB.
           DISPLAY "REL-READ-LOCKS=" STRB.
           MOVE 1 TO RKA. MOVE "REL-NEWA" TO RRECA.
           REWRITE RRECA.
           DISPLAY "REL-REWRITE-NOT-OPEN=" STRA.
           DELETE RA.
           DISPLAY "REL-DELETE-NOT-OPEN=" STRA.
           CLOSE RB.
           GOBACK.
       END PROGRAM W73BPB1194.
      *>--- test
      *> id: pb5076-delete-without-invalid-key-85
      *> rules: [GR-14.9.10.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5076 - 1985:IX.4.3.3 SR2: "The INVALID KEY phrase must be specified for a DELETE statement which references a file which
      *>   is not in sequential access mode and for which an applicable USE AFTER STANDARD EXCEPTION procedure is not specified." (cite.py: OK).
      *>   XF is in random access mode and the program has no declaratives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5076N5.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN I-O XF.
           MOVE "AA" TO XK.
           DELETE XF RECORD.
           CLOSE XF.
           STOP RUN.
      *>--- test
      *> id: pb242_delete_lock_release_indexed
      *> rules: [GR-14.9.10.4-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB242 - ISO §2023:14.9.10.4 GR7 on an INDEXED file, under
      *> LOCK MODE IS AUTOMATIC, through BOTH ways a DELETE identifies
      *> its record: the prime record key (random/dynamic access, GR3)
      *> and the last record read (sequential access, GR2). The lock
      *> a READ set must be found and released under the SAME record
      *> identity the DELETE computes; the relative twin is
      *> pb242_delete_record_lock_release (single AND multiple locking).
      *> cite.py: OK  §2023:14.9.10.4 GR7a.1  (General rules) - "A lock
      *>   held by that file connector on the deleted record is
      *>   released at the completion of the successful execution of
      *>   the DELETE RECORD statement."
      *> cite.py: OK  §2023:14.9.10.4 GR7a.2  (General rules) - "A lock
      *>   held by that file connector on another record is released
      *>   at the beginning of the execution of the DELETE RECORD
      *>   statement."
      *> cite.py: OK  §2023:14.9.10.4 GR3  (General rules) - indexed, random
      *>   or dynamic: "the record identified by the content of the
      *>   prime record key data item"
      *> cite.py: OK  §2023:14.9.10.4 GR2  (General rules) - sequential
      *>   access: the last I-O statement "shall have been a
      *>   successfully executed READ statement"; that record goes
      *> cite.py: OK  §2023:12.4.5.9.4 GR4  (General rules) - AUTOMATIC:
      *>   "Records are locked when any READ statement is executed."
      *> cite.py: OK  §2023:12.4.5.9.4 GR5  (General rules) - MANUAL (the
      *>   observer Q): "Records locks are obtained only when the LOCK
      *>   phrase is explicitly specified on an I-O statement."
      *> cite.py: OK  §2023:14.9.30.4 GR9  (General rules) - a READ of "the
      *>   record identified for access is locked by another file
      *>   connector" -> record operation conflict condition (51,
      *>   §2023:9.1.13.8 GR1)
      *> cite.py: OK  §2023:14.9.51.4 GR36  (General rules) - a WRITE of a
      *>   prime key no record has (the deleted one's) inserts it
      *> Derivation of the expected lines (Q never locks; 51 = locked
      *> by another connector, 00 = free):
      *>  S1: P READ K001 (AUTOMATIC locks it) -> Q1=51. P DELETE K001
      *>      -> 00, a) 1. releases at completion: Q WRITE K001 -> 00,
      *>      Q READ K001 -> 00 with Q's record.
      *>  S2: P READ K002 -> Q2=51. P DELETE K003 -> 00; a) 2. had
      *>      released the lock on K002 at the beginning -> Q2=00.
      *>  S3: CLOSE P. W (sequential access) READs its first record
      *>      K001 (locked) -> Q1=51. W DELETE (the record just read,
      *>      GR2) -> 00, a) 1. -> Q WRITE K001 -> 00, READ -> 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB242X.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-FILE ASSIGN TO "PB242X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS P-K
               FILE STATUS IS P-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT W-FILE ASSIGN TO "PB242X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS W-K
               FILE STATUS IS W-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC.
           SELECT Q-FILE ASSIGN TO "PB242X.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS Q-K
               FILE STATUS IS Q-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD P-FILE.
       01 P-REC.
          05 P-K PIC X(4).
          05 P-D PIC X(6).
       FD W-FILE.
       01 W-REC.
          05 W-K PIC X(4).
          05 W-D PIC X(6).
       FD Q-FILE.
       01 Q-REC.
          05 Q-K PIC X(4).
          05 Q-D PIC X(6).
       WORKING-STORAGE SECTION.
       01 P-ST  PIC XX.
       01 W-ST  PIC XX.
       01 Q-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P-FILE.
           MOVE "K001AAAAAA" TO P-REC. WRITE P-REC.
           MOVE "K002BBBBBB" TO P-REC. WRITE P-REC.
           MOVE "K003CCCCCC" TO P-REC. WRITE P-REC.
           CLOSE P-FILE.
           OPEN I-O P-FILE.
           OPEN I-O Q-FILE.
           DISPLAY "OPEN P=" P-ST " Q=" Q-ST.
      *> S1: the deleted record's own lock, by prime record key.
           MOVE "K001" TO P-K. READ P-FILE.
           DISPLAY "S1 READ=" P-ST.
           MOVE "K001" TO Q-K. READ Q-FILE.
           DISPLAY "S1 Q1=" Q-ST.
           DELETE P-FILE RECORD.
           DISPLAY "S1 DEL=" P-ST.
           MOVE "K001QQQQQQ" TO Q-REC. WRITE Q-REC.
           DISPLAY "S1 QWRITE=" Q-ST.
           MOVE "K001" TO Q-K. READ Q-FILE.
           DISPLAY "S1 Q1=" Q-ST " " Q-REC.
      *> S2: a lock on another record goes at the beginning.
           MOVE "K002" TO P-K. READ P-FILE.
           MOVE "K002" TO Q-K. READ Q-FILE.
           DISPLAY "S2 Q2=" Q-ST.
           MOVE "K003" TO P-K. DELETE P-FILE RECORD.
           DISPLAY "S2 DEL=" P-ST.
           MOVE "K002" TO Q-K. READ Q-FILE.
           DISPLAY "S2 Q2=" Q-ST " " Q-REC.
           CLOSE P-FILE.
      *> S3: sequential access - the record last read is deleted.
           OPEN I-O W-FILE.
           READ W-FILE.
           DISPLAY "S3 READ=" W-ST " " W-REC.
           MOVE "K001" TO Q-K. READ Q-FILE.
           DISPLAY "S3 Q1=" Q-ST.
           DELETE W-FILE RECORD.
           DISPLAY "S3 DEL=" W-ST.
           MOVE "K001ZZZZZZ" TO Q-REC. WRITE Q-REC.
           DISPLAY "S3 QWRITE=" Q-ST.
           MOVE "K001" TO Q-K. READ Q-FILE.
           DISPLAY "S3 Q1=" Q-ST " " Q-REC.
           CLOSE W-FILE Q-FILE.
           GOBACK.
       END PROGRAM PB242X.
      *>--- test
      *> id: pb242_delete_record_lock_release
      *> rules: [GR-14.9.10.4-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB242 - ISO §2023:14.9.10.4 GR7, the DELETE RECORD
      *> record-lock release rules, observed end to end through a
      *> second connector (the statement's single- AND multiple-
      *> locking arms, on success and on failure).
      *> "7) If record locks are in effect and the file is not subject
      *> to an active APPLY COMMIT clause, the following actions take
      *> place:
      *>  a) If single record locking is specified for the file
      *>  connector associated with file-name-1:
      *>  1. A lock held by that file connector on the deleted record
      *>  is released at the completion of the successful execution of
      *>  the DELETE RECORD statement.
      *>  2. A lock held by that file connector on another record is
      *>  released at the beginning of the execution of the DELETE
      *>  RECORD statement.
      *>  b) If multiple record locking is specified for the file
      *>  connector associated with file-name-1, all locks held on the
      *>  deleted record are released at the completion of the
      *>  successful execution of the DELETE RECORD statement."
      *> cite.py: OK  §2023:14.9.10.4 GR7  (General rules) - lead-in, a) 1.,
      *>   a) 2. and b) each checked separately
      *> cite.py: OK  §2023:14.9.10.4 GR4  (General rules) - relative,
      *>   random: the record "identified by the content of the
      *>   relative key data item"; not present -> invalid key
      *> cite.py: OK  §2023:14.9.10.4 GR5  (General rules) - "the identified
      *>   record has been logically removed from the physical file
      *>   and can no longer be accessed"
      *> cite.py: OK  §2023:14.9.10.4 GR6a  (General rules) - conflict:
      *>   "The record is not logically removed, and may be accessed."
      *> cite.py: OK  §2023:12.4.5.9.4 GR5  (General rules) - MANUAL: "Records
      *>   locks are obtained only when the LOCK phrase is explicitly
      *>   specified on an I-O statement."
      *> cite.py: OK  §2023:12.4.5.9.4 GR6  (General rules) - single locking
      *>   is implied by LOCK MODE without LOCK ON; "Execution of any
      *>   I-O statement except START releases any previously locked
      *>   record in that file for that file connector."
      *> cite.py: OK  §2023:12.4.5.9.4 GR7  (General rules) - MULTIPLE: "a
      *>   file connector is permitted to have more than one record of
      *>   a file locked"
      *> cite.py: OK  §2023:14.9.30.4 GR9  (General rules) - a READ of "the
      *>   record identified for access is locked by another file
      *>   connector" -> record operation conflict condition
      *> cite.py: OK  §2023:9.1.13.8 GR1  (Record operation conflict condition
      *>   with unsuccessful completion) - "I-O status = 51."
      *> cite.py: OK  §2023:14.9.51.4 GR32  (General rules) - a relative I-O
      *>   random WRITE inserts the record at the relative key's number
      *> cite.py: OK  §2023:9.1.16   (Record locking) - "all record locks
      *>   established for a file are released by the execution of an
      *>   explicit or implicit CLOSE statement for the file."
      *> No APPLY COMMIT clause is written here, so GR7's antecedent
      *> reduces to "record locks are in effect" - here, MANUAL mode
      *> with an explicit WITH LOCK.
      *> Probe: observer connector Q (LOCK MODE MANUAL, never locks)
      *> READs a record randomly: 51 = locked by another connector,
      *> 00 = not locked, 23 = no such record. Q also WRITEs a deleted
      *> slot back, so that a lock left on the DELETED record's id
      *> would show as 51 on Q's next READ of it. R holds a lock for
      *> the conflict case. Every sharing connector states SHARING
      *> WITH ALL OTHER explicitly (no implementor default is relied
      *> on). P = single locking (LOCK MODE MANUAL), M = multiple.
      *> Derivation of the expected lines:
      *>  S1: P READ 1 WITH LOCK -> Q1=51. P DELETE 1 -> 00; a) 1.
      *>      releases P's lock on the deleted record at completion.
      *>      Q WRITE 1 -> 00 (slot free, GR5) and Q READ 1 -> 00 with
      *>      Q's record: no lock is left on record 1.
      *>  S2: P READ 2 WITH LOCK -> Q2=51. P DELETE 3 (not locked) ->
      *>      00. a) 2. released the lock on 2 -> Q2=00; Q3=23 (GR5).
      *>  S3: P READ 2 WITH LOCK -> Q2=51. P DELETE 9 (no such slot) ->
      *>      invalid key, 23 (GR4). The lock on 2 is on another record,
      *>      released "at the beginning" (a) 2.), so although the
      *>      DELETE failed -> Q2=00.
      *>  S4: P READ 2 WITH LOCK; R READ 4 WITH LOCK. P DELETE 4 ->
      *>      51 (GR6, no RETRY phrase). a) 2. ran first, at the
      *>      beginning -> Q2=00; R still locks 4 -> Q4=51. CLOSE R
      *>      (§2023:9.1.16) -> Q4=00 DDDDDDDDDD: GR6 a) left it present.
      *>  S5: M READ 2 WITH LOCK, READ 4 WITH LOCK (both kept,
      *>      §2023:12.4.5.9.4 GR7) -> Q2=51, Q4=51. M DELETE 4 -> 00. b)
      *>      frees the deleted record's lock only: the lock on 2
      *>      survives -> Q2=51; Q WRITE 4 -> 00, Q READ 4 -> 00 with
      *>      Q's record.
      *>  S6: M READ 5 WITH LOCK -> Q5=51. M DELETE 9 -> 23 (GR4).
      *>      Multiple locking releases nothing at the beginning and b)
      *>      needs a successful DELETE -> Q2=51, Q5=51.
      *>  S7: CLOSE M releases all its locks (§2023:9.1.16) -> Q2=00,
      *>      Q5=00. Final contents: 1 = Q's, 2 = BBBB, 3 deleted,
      *>      4 = Q's, 5 = EEEE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB242D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "PB242D.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S-ST
               SHARING WITH NO OTHER.
           SELECT P-FILE ASSIGN TO "PB242D.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS P-KEY
               FILE STATUS IS P-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT M-FILE ASSIGN TO "PB242D.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS M-KEY
               FILE STATUS IS M-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT Q-FILE ASSIGN TO "PB242D.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS Q-KEY
               FILE STATUS IS Q-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT R-FILE ASSIGN TO "PB242D.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-KEY
               FILE STATUS IS R-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD S-FILE.
       01 S-REC PIC X(10).
       FD P-FILE.
       01 P-REC PIC X(10).
       FD M-FILE.
       01 M-REC PIC X(10).
       FD Q-FILE.
       01 Q-REC PIC X(10).
       FD R-FILE.
       01 R-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 S-ST  PIC XX.
       01 P-ST  PIC XX.
       01 M-ST  PIC XX.
       01 Q-ST  PIC XX.
       01 R-ST  PIC XX.
       01 P-KEY PIC 9(4).
       01 M-KEY PIC 9(4).
       01 Q-KEY PIC 9(4).
       01 R-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S-FILE.
           MOVE "AAAAAAAAAA" TO S-REC. WRITE S-REC.
           MOVE "BBBBBBBBBB" TO S-REC. WRITE S-REC.
           MOVE "CCCCCCCCCC" TO S-REC. WRITE S-REC.
           MOVE "DDDDDDDDDD" TO S-REC. WRITE S-REC.
           MOVE "EEEEEEEEEE" TO S-REC. WRITE S-REC.
           CLOSE S-FILE.
           OPEN I-O P-FILE.
           OPEN I-O Q-FILE.
           OPEN I-O R-FILE.
           DISPLAY "OPEN P=" P-ST " Q=" Q-ST " R=" R-ST.
      *> S1: single locking, the deleted record's own lock is
      *> released at completion.
           MOVE 1 TO P-KEY.
           READ P-FILE WITH LOCK.
           DISPLAY "S1 READ=" P-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S1 Q1=" Q-ST.
           DELETE P-FILE RECORD.
           DISPLAY "S1 DEL=" P-ST.
           MOVE 1 TO Q-KEY.
           WRITE Q-REC FROM "Q1-REWRITE".
           DISPLAY "S1 QWRITE1=" Q-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S1 Q1=" Q-ST " " Q-REC.
      *> S2: single locking, a lock on another record is released.
           MOVE 2 TO P-KEY.
           READ P-FILE WITH LOCK.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S2 Q2=" Q-ST.
           MOVE 3 TO P-KEY.
           DELETE P-FILE RECORD.
           DISPLAY "S2 DEL=" P-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S2 Q2=" Q-ST " " Q-REC.
           MOVE 3 TO Q-KEY. READ Q-FILE.
           DISPLAY "S2 Q3=" Q-ST.
      *> S3: released at the beginning although the DELETE fails.
           MOVE 2 TO P-KEY.
           READ P-FILE WITH LOCK.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S3 Q2=" Q-ST.
           MOVE 9 TO P-KEY.
           DELETE P-FILE RECORD
               INVALID KEY DISPLAY "S3 INVALID KEY"
           END-DELETE.
           DISPLAY "S3 DEL=" P-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S3 Q2=" Q-ST " " Q-REC.
      *> S4: released at the beginning, ahead of the GR6 conflict.
           MOVE 2 TO P-KEY.
           READ P-FILE WITH LOCK.
           MOVE 4 TO R-KEY.
           READ R-FILE WITH LOCK.
           DISPLAY "S4 RREAD=" R-ST.
           MOVE 4 TO P-KEY.
           DELETE P-FILE RECORD.
           DISPLAY "S4 DEL=" P-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S4 Q2=" Q-ST " " Q-REC.
           MOVE 4 TO Q-KEY. READ Q-FILE.
           DISPLAY "S4 Q4=" Q-ST.
           CLOSE R-FILE.
           MOVE 4 TO Q-KEY. READ Q-FILE.
           DISPLAY "S4 Q4=" Q-ST " " Q-REC.
           CLOSE P-FILE.
      *> S5: multiple locking, only the deleted record's lock goes.
           OPEN I-O M-FILE.
           MOVE 2 TO M-KEY. READ M-FILE WITH LOCK.
           DISPLAY "S5 READ2=" M-ST.
           MOVE 4 TO M-KEY. READ M-FILE WITH LOCK.
           DISPLAY "S5 READ4=" M-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S5 Q2=" Q-ST.
           MOVE 4 TO Q-KEY. READ Q-FILE.
           DISPLAY "S5 Q4=" Q-ST.
           MOVE 4 TO M-KEY.
           DELETE M-FILE RECORD.
           DISPLAY "S5 DEL=" M-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S5 Q2=" Q-ST.
           MOVE 4 TO Q-KEY.
           WRITE Q-REC FROM "Q4-REWRITE".
           DISPLAY "S5 QWRITE4=" Q-ST.
           MOVE 4 TO Q-KEY. READ Q-FILE.
           DISPLAY "S5 Q4=" Q-ST " " Q-REC.
      *> S6: multiple locking, a failed DELETE releases nothing.
           MOVE 5 TO M-KEY. READ M-FILE WITH LOCK.
           MOVE 5 TO Q-KEY. READ Q-FILE.
           DISPLAY "S6 Q5=" Q-ST.
           MOVE 9 TO M-KEY.
           DELETE M-FILE RECORD
               INVALID KEY DISPLAY "S6 INVALID KEY"
           END-DELETE.
           DISPLAY "S6 DEL=" M-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S6 Q2=" Q-ST.
           MOVE 5 TO Q-KEY. READ Q-FILE.
           DISPLAY "S6 Q5=" Q-ST.
      *> S7: CLOSE releases every lock.
           CLOSE M-FILE.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S7 Q1=" Q-ST " " Q-REC.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S7 Q2=" Q-ST " " Q-REC.
           MOVE 3 TO Q-KEY. READ Q-FILE.
           DISPLAY "S7 Q3=" Q-ST.
           MOVE 4 TO Q-KEY. READ Q-FILE.
           DISPLAY "S7 Q4=" Q-ST " " Q-REC.
           MOVE 5 TO Q-KEY. READ Q-FILE.
           DISPLAY "S7 Q5=" Q-ST " " Q-REC.
           CLOSE Q-FILE.
           GOBACK.
       END PROGRAM PB242D.
      *>--- test
      *> id: l1_delete_record_area_unchanged
      *> rules: [GR-14.9.10.4-8]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.10.4 GR8 - "The execution of a DELETE RECORD statement
      *> does not affect the content of the record area or the content
      *> of the data item referenced by the data-name specified in the
      *> DEPENDING ON phrase of the RECORD clause associated with
      *> file-name-1."
      *> Both items are loaded with SENTINEL values the file could not
      *> have produced (text that is in no record; a length no record
      *> was written at), and the DELETE must leave them exactly so.
      *> GR8 is not conditioned on success, so the second leg repeats
      *> the reads after an UNSUCCESSFUL delete ('43' - 9.1.13.7 item 3
      *> with 14.9.10.4 GR2: the last I-O statement before a
      *> sequential-access DELETE was not a successful READ).
      *> The "]" terminator pins the FULL 8-character field, so a
      *> blank-fill or a re-splice of the area would show.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DEL02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1del02.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F
           RECORD IS VARYING IN SIZE FROM 3 TO 8 CHARACTERS
               DEPENDING ON WS-LEN.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST  PIC XX.
       01 WS-LEN PIC 9(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           MOVE 8 TO WS-LEN
           MOVE "AAAAAAAA" TO F-REC
           WRITE F-REC
           MOVE 8 TO WS-LEN
           MOVE "BBBBBBBB" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
      *> WS-LEN is forced OFF the true length before the READ, so the
      *> LEN= below measures 13.18.43.4 GR15 (a successful READ stores
      *> the just-read byte count into the DEPENDING item) and not the
      *> leftover MOVE that sized the WRITE.  99 is safe: 13.18.43.4
      *> GR14's bound check is on a record TO BE WRITTEN only.
           MOVE 99 TO WS-LEN
           READ F AT END CONTINUE END-READ
           DISPLAY "READ=" WS-ST " " F-REC "] LEN=" WS-LEN
      *> Sentinels the DELETE must not disturb.
           MOVE "SENTINEL" TO F-REC
           MOVE 3 TO WS-LEN
           DELETE F RECORD
           DISPLAY "DEL=" WS-ST
           DISPLAY "AREA=" F-REC "]"
           DISPLAY "DEP=" WS-LEN
      *> Unsuccessful leg: no successful READ immediately precedes this
      *> DELETE, so it is '43' - and GR8 still holds.
           MOVE "SECOND" TO F-REC
           MOVE 6 TO WS-LEN
           DELETE F RECORD
           DISPLAY "DEL2=" WS-ST
           DISPLAY "AREA2=" F-REC "]"
           DISPLAY "DEP2=" WS-LEN
           CLOSE F
           GOBACK.
       END PROGRAM L1DEL02.
      *>--- test
      *> id: l1_delete_fpi_unaffected
      *> rules: [GR-14.9.10.4-9]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.10.4 GR9 - "The file position indicator is not
      *> affected by the execution of a DELETE RECORD statement."
      *> (9.1.11: "The setting of the file position indicator is
      *> affected only by the CLOSE, OPEN, READ, and START statements" -
      *> DELETE is not in that list.)
      *> The FPI is observable only through the record the NEXT
      *> sequential READ selects, so each leg reads twice (14.9.30.4
      *> GR21 relative rule f leaves the FPI at the RRN made available,
      *> here 2), deletes, then reads again: GR21 relative rule c then
      *> selects "the first existing record in the physical file whose
      *> relative key number is greater than the file position
      *> indicator", i.e. RRN 3.
      *> LEG A (ACCESS SEQUENTIAL, GR2 - the deleted record IS the one
      *> at the FPI): READ3 must be R003. A DELETE that invalidated the
      *> FPI would give '46'/'10'; one that restarted it would give
      *> R001; one that advanced it would skip to R004.
      *> LEG B (ACCESS DYNAMIC, GR4 - the deleted record is named by the
      *> RELATIVE KEY item and is NOT the one at the FPI): deleting RRN
      *> 4 while the FPI holds 2 leaves the FPI at 2, so GREAD3 is S003
      *> and the following READ is the at-end '10' (RRN 4 is gone).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DEL03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1del03a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "l1del03b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS G-K
               FILE STATUS IS G-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 G-ST PIC XX.
       01 G-K  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
      *> LEG A - sequential access.
           OPEN OUTPUT F
           MOVE "R001" TO F-REC
           WRITE F-REC
           MOVE "R002" TO F-REC
           WRITE F-REC
           MOVE "R003" TO F-REC
           WRITE F-REC
           MOVE "R004" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           DISPLAY "READ1=" F-ST " " F-REC
           READ F AT END CONTINUE END-READ
           DISPLAY "READ2=" F-ST " " F-REC
           DELETE F RECORD
           DISPLAY "DEL=" F-ST
           READ F AT END CONTINUE END-READ
           DISPLAY "READ3=" F-ST " " F-REC
           READ F AT END CONTINUE END-READ
           DISPLAY "READ4=" F-ST " " F-REC
           READ F AT END DISPLAY "EOF=" F-ST END-READ
           CLOSE F
      *> LEG B - dynamic access; the deleted record is not the one the
      *> file position indicator designates.
           OPEN OUTPUT G
           MOVE 1 TO G-K
           MOVE "S001" TO G-REC
           WRITE G-REC
           MOVE 2 TO G-K
           MOVE "S002" TO G-REC
           WRITE G-REC
           MOVE 3 TO G-K
           MOVE "S003" TO G-REC
           WRITE G-REC
           MOVE 4 TO G-K
           MOVE "S004" TO G-REC
           WRITE G-REC
           CLOSE G
           OPEN I-O G
           READ G NEXT AT END CONTINUE END-READ
           DISPLAY "GREAD1=" G-ST " " G-REC
           READ G NEXT AT END CONTINUE END-READ
           DISPLAY "GREAD2=" G-ST " " G-REC
           MOVE 4 TO G-K
           DELETE G RECORD
           DISPLAY "GDEL=" G-ST
           READ G NEXT AT END CONTINUE END-READ
           DISPLAY "GREAD3=" G-ST " " G-REC
           READ G NEXT AT END DISPLAY "GEOF=" G-ST END-READ
           CLOSE G
           GOBACK.
       END PROGRAM L1DEL03.
      *>--- test
      *> id: l1-delete-record-implicit-sequential-organization
      *> rules: [SR-14.9.10.3-1]
      *> portable: unverified
      *>---
      *> ISO 14.9.10.3 SR1 with 12.4.5.10.3 GR6 - "When the
      *> ORGANIZATION clause is not specified, sequential organization
      *> with the RECORD SEQUENTIAL phrase is implied." F carries NO
      *> ORGANIZATION clause, so it IS a file with sequential
      *> organization, and SR1 therefore rejects the
      *> DELETE RECORD statement (COBOL0865). This is the arm a check
      *> written against an explicitly-written clause would miss - the
      *> sibling of l1-delete-record-sequential-organization.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DELN2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1deln2.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F
           DELETE F RECORD
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: l1-delete-record-sequential-organization
      *> rules: [SR-14.9.10.3-1]
      *> portable: unverified
      *>---
      *> ISO 14.9.10.3 SR1 - "The DELETE RECORD statement shall not be
      *> specified for a file with sequential organization." F is
      *> written ORGANIZATION IS SEQUENTIAL (12.4.5.10.3 GR3), so the
      *> DELETE RECORD statement is rejected (COBOL0865). The rule
      *> carries no edition delta, so every edition rejects.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DELN1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1deln1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F
           DELETE F RECORD
           CLOSE F
           STOP RUN.
      *>--- test
      *> id: delete-record-invalid-key-sequential-access
      *> rules: [SR-14.9.10.3-2]
      *> portable: unverified
      *>---
      *> ISO 14.9.10.3 SR2: "The INVALID KEY and the NOT INVALID KEY
      *> phrases shall not be specified for a DELETE RECORD statement that
      *> references a file that is in sequential access mode."
      *> Tolerated (warning, bind unchanged) under --permissive: the L1-L3
      *> CCVS phrase-placement leniency family (kb/Work PB144).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB144N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "n1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS R-K.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 R-K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O R
           READ R
           DELETE R RECORD
               INVALID KEY CONTINUE
           END-DELETE
           STOP RUN.
      *>--- test
      *> id: pb1154-delete-file-multi-in-f3
      *> rules: [SR-14.9.10.3-4]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.10.3 SR4 — "A DELETE FILE statement that specifies more than one
      *> file-name shall not be specified in imperative-statement-1 in an
      *> exception-checking PERFORM statement."
      *>   cite.py: OK  §2023:14.9.10.3 SR4  (Syntax rules)
      *> The statement is the only violation; the program is otherwise legal.
      *> Expected: COBOL1613, positioned at the offending statement (kb/Work PB1154).
      *> ONLY 2023 is named: the exception-checking PERFORM is new in
      *> COBOL-2023 (Annex E.3.3 item 36).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1154H.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb1154h1.dat"
               ORGANIZATION LINE SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb1154h2.dat"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM
               DELETE FILE F1 F2
           WHEN EC-I-O
               DISPLAY "A"
           END-PERFORM.
           STOP RUN.
