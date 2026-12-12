      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2rd-format-arms
      *> rules: [2002-FMT-14.8.29.1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.1 (general format) - the READ arms the other
      *>   2002 READ cases do not write: format 1 PREVIOUS, INTO, AT END
      *>   with NOT AT END, ADVANCING ON LOCK (ON written), WITH LOCK,
      *>   NEXT and RECORD written and omitted, a retry-phrase (S3),
      *>   AT END ended by a period; format 2 INTO, WITH LOCK, WITH
      *>   NO LOCK, INVALID KEY
      *>   with NOT INVALID KEY, KEY IS data-name-1 and KEY IS
      *>   record-key-name-1 (AK, an ALTERNATE RECORD KEY ... SOURCE
      *>   IS IX-D). (NEXT with the lock brackets, format 2 RETRY and
      *>   ADVANCING LOCK without ON: pb331_read_lock_brackets.)
      *> DERIVATION (2002 text only). IX holds 1one 2two 3thr; LOCK MODE
      *>   IS MANUAL, so the LOCK phrases are allowed (SR5) and no other
      *>   connector holds a lock (GR7, GR11, GR19 change nothing here).
      *>   R1 random READ of key 2 INTO W: NOT INVALID KEY runs after
      *>     the move (GR12c, GR4b): R1 2two.
      *>   R2 key 9 is absent: the invalid key condition, status 23
      *>     (GR29, §2002:9.1.12.4): R2 INVALID 23.
      *>   R3 KEY IS AK with IX-D = thr and IX-K = 9: AK is the key of
      *>     reference (GR27), so the prime key's 9 is not consulted:
      *>     R3 3thr.
      *>   START KEY = IX-K with 3 sets the position to 3
      *>     (§2002:14.8.37.3 GR17e). P1 PREVIOUS takes the first
      *>     record <= 3 (GR18c): P1 3thr. P2 takes the record < 3
      *>     (GR18d): P2 2two. P3: P3 1one. P4 finds none: at end, status 10 (GR18,
      *>     GR21b): P4 END 10.
      *>   SQ holds AAAA BBBB: S1 NEXT INTO: S1 AAAA; S2 (NEXT implied,
      *>     SR7): S2 BBBB; S3 RETRY 2 TIMES meets no sharing or record
      *>     operation conflict on this one connector, so RETRY has no
      *>     effect (§2002:14.6.8.2 GR4), and at end: S3 END 10.
      *> A compiler that refuses a form, reads forward on PREVIOUS,
      *>   ignores the alternate key or binds AT END and NOT AT END
      *>   (or the INVALID KEY pair) the wrong way round fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RDFMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "g2rdfmtx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-K
               ALTERNATE RECORD KEY IS AK SOURCE IS IX-D
               LOCK MODE IS MANUAL
               FILE STATUS IS FS.
           SELECT SQ ASSIGN TO "g2rdfmts.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IX-R.
          05 IX-K PIC X.
          05 IX-D PIC X(3).
       FD SQ.
       01 SQ-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS  PIC XX.
       01 FS2 PIC XX.
       01 W   PIC X(4).
       PROCEDURE DIVISION.
       M-0.
           OPEN OUTPUT IX SQ
           MOVE "1one" TO IX-R WRITE IX-R
           MOVE "2two" TO IX-R WRITE IX-R
           MOVE "3thr" TO IX-R WRITE IX-R
           WRITE SQ-R FROM "AAAA"
           WRITE SQ-R FROM "BBBB"
           CLOSE IX SQ
           OPEN I-O IX
           MOVE "2" TO IX-K
           READ IX RECORD INTO W WITH LOCK KEY IS IX-K
               INVALID KEY DISPLAY "R1 INVALID"
               NOT INVALID KEY DISPLAY "R1 " W
           END-READ
           MOVE "9" TO IX-K
           READ IX WITH NO LOCK KEY IS IX-K
               INVALID KEY DISPLAY "R2 INVALID " FS
               NOT INVALID KEY DISPLAY "R2 FOUND"
           END-READ
           MOVE "thr" TO IX-D
           MOVE "9" TO IX-K
           READ IX KEY IS AK
               INVALID KEY DISPLAY "R3 INVALID"
               NOT INVALID KEY DISPLAY "R3 " IX-R
           END-READ
           MOVE "3" TO IX-K
           START IX KEY = IX-K
           READ IX PREVIOUS RECORD INTO W WITH LOCK
               AT END DISPLAY "P1 END"
               NOT AT END DISPLAY "P1 " W
           END-READ
           READ IX PREVIOUS
               AT END DISPLAY "P2 END"
               NOT AT END DISPLAY "P2 " IX-R
           END-READ
           READ IX PREVIOUS RECORD IGNORING LOCK
           DISPLAY "P3 " IX-R
           READ IX PREVIOUS
               AT END DISPLAY "P4 END " FS
               NOT AT END DISPLAY "P4 " IX-R
           END-READ
           CLOSE IX
           OPEN INPUT SQ
           READ SQ NEXT RECORD INTO W ADVANCING ON LOCK
               AT END DISPLAY "S1 END"
               NOT AT END DISPLAY "S1 " W
           END-READ
           READ SQ RECORD
               AT END DISPLAY "S2 END"
               NOT AT END DISPLAY "S2 " SQ-R.
           READ SQ RETRY 2 TIMES AT END DISPLAY "S3 END " FS2.
           CLOSE SQ
           GOBACK.
       END PROGRAM G2RDFMT.
      *>--- test
      *> id: g2_read_not_open_47
      *> rules: [2002-GR-14.8.29.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR1 - "The open mode of the file connector
      *> referenced by file-name-1 shall be input or I-O. If it is any
      *> other value, the execution of the READ statement is
      *> unsuccessful and the I-O status value for file-name-1 is set
      *> to '47'." §2002:9.1.12.6 gives 47 the same meaning.
      *> Every arm below is a connector NOT open in input or I-O mode:
      *> never opened, open OUTPUT, open EXTEND; sequential, relative
      *> and indexed; sequential (NEXT/AT END) and random (KEY/INVALID
      *> KEY) reads. Each leg can fail by any other status.
      *>  - INTO: §2002:14.8.29.3 GR4 "If the execution of a READ
      *>    statement with the INTO phrase is unsuccessful, the content
      *>    of the data item referenced by identifier-1 is unchanged",
      *>    so W stays KEEP (fails if the read moved anything).
      *>  - AT END / INVALID KEY: 47 is neither condition, so by
      *>    §2002:14.8.29.3 GR12 "the AT END phrase or the INVALID KEY
      *>    phrase is ignored"; no "TAKEN" line may appear.
      *>  - 47 is fatal (§2002:9.1.12); the implementor's choice to
      *>    continue when the connector has a FILE STATUS clause is
      *>    docs/conformance/7/DOC-A.1-103.md, so each DISPLAY runs.
      *>  - Controls: OPEN I-O on RL and OPEN INPUT on SQ are the
      *>    admitted modes; both files are empty, so the read finds no
      *>    record (§2002:14.8.29.3 GR18) and gives 10, never 47.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "g2rd01s.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS IS S1.
           SELECT RL ASSIGN TO "g2rd01r.dat"
               ORGANIZATION RELATIVE ACCESS DYNAMIC
               RELATIVE KEY RK FILE STATUS IS S2.
           SELECT IX ASSIGN TO "g2rd01i.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY IX-K FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-R PIC X(4).
       FD RL.
       01 RL-R PIC X(4).
       FD IX.
       01 IX-R.
          05 IX-K PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       01 RK PIC 9(4) VALUE 1.
       01 W PIC X(4) VALUE "KEEP".
       PROCEDURE DIVISION.
       MAIN.
           READ SQ INTO W AT END DISPLAY "SQ-NOTOPEN AT END TAKEN"
           END-READ.
           DISPLAY "SQ-NOTOPEN=" S1 " W=" W.
           OPEN OUTPUT SQ.
           READ SQ INTO W AT END DISPLAY "SQ-OUT AT END TAKEN"
           END-READ.
           DISPLAY "SQ-OUTPUT=" S1 " W=" W.
           CLOSE SQ.
           OPEN EXTEND SQ.
           READ SQ AT END DISPLAY "SQ-EXT AT END TAKEN" END-READ.
           DISPLAY "SQ-EXTEND=" S1.
           CLOSE SQ.
           OPEN OUTPUT RL.
           READ RL INVALID KEY DISPLAY "RL INVALID TAKEN" END-READ.
           DISPLAY "RL-OUT-RANDOM=" S2.
           READ RL NEXT AT END DISPLAY "RL AT END TAKEN" END-READ.
           DISPLAY "RL-OUT-NEXT=" S2.
           CLOSE RL.
           OPEN I-O RL.
           READ RL NEXT AT END DISPLAY "RL-IO AT END" END-READ.
           DISPLAY "RL-IO-NEXT=" S2.
           CLOSE RL.
           OPEN OUTPUT IX.
           MOVE "AAAA" TO IX-K.
           READ IX KEY IS IX-K INVALID KEY DISPLAY "IX INVALID TAKEN"
           END-READ.
           DISPLAY "IX-OUT-RANDOM=" S3.
           READ IX NEXT AT END DISPLAY "IX AT END TAKEN" END-READ.
           DISPLAY "IX-OUT-NEXT=" S3.
           CLOSE IX.
           OPEN INPUT SQ.
           READ SQ AT END DISPLAY "SQ-IN AT END" END-READ.
           DISPLAY "SQ-INPUT=" S1.
           CLOSE SQ.
           GOBACK.
       END PROGRAM G2RD02.
      *>--- test
      *> id: g2_read_record_available
      *> rules: [2002-GR-14.8.29.3-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR14 - "a record is available to the runtime
      *> element prior to the execution of imperative-statement-2 or
      *> imperative-statement-4, if specified, or prior to the
      *> execution of any statement following the READ statement, if
      *> imperative-statement-2 or imperative-statement-4 is not
      *> specified." Each arm clears the record area first, so a
      *> record not yet available shows spaces (or the old value):
      *> NAE  sequential READ ... INTO ... NOT AT END: R001 is in the
      *>      record area and, by GR4, in W when imperative-statement-2
      *>      runs.
      *> NXT  sequential READ with no phrase: R002 is there for the
      *>      next statement.
      *> NIK  random READ ... KEY ... NOT INVALID KEY: the K002 record
      *>      (D002) is there when imperative-statement-4 runs.
      *> RND  random READ with no phrase (§2002:14.8.29.2 SR8: no NEXT
      *>      is implied, so by GR16 a random read on the prime key):
      *>      D001 is there for the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "g2rd14s.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS IS S1.
           SELECT IX ASSIGN TO "g2rd14i.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY IX-K FILE STATUS IS S3.
       DATA DIVISION.
       FILE SECTION.
       FD SQ.
       01 SQ-R PIC X(4).
       FD IX.
       01 IX-R.
          05 IX-K PIC X(4).
          05 IX-D PIC X(4).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S3 PIC XX.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQ.
           MOVE "R001" TO SQ-R. WRITE SQ-R.
           MOVE "R002" TO SQ-R. WRITE SQ-R.
           CLOSE SQ.
           OPEN OUTPUT IX.
           MOVE "K001" TO IX-K. MOVE "D001" TO IX-D. WRITE IX-R.
           MOVE "K002" TO IX-K. MOVE "D002" TO IX-D. WRITE IX-R.
           CLOSE IX.
           OPEN INPUT SQ.
           MOVE SPACES TO SQ-R W.
           READ SQ INTO W
               NOT AT END DISPLAY "NAE SQ-R=" SQ-R " W=" W
           END-READ.
           MOVE SPACES TO SQ-R.
           READ SQ.
           DISPLAY "NXT SQ-R=" SQ-R.
           CLOSE SQ.
           OPEN INPUT IX.
           MOVE "K002" TO IX-K. MOVE SPACES TO IX-D.
           READ IX KEY IS IX-K
               NOT INVALID KEY DISPLAY "NIK IX-D=" IX-D
           END-READ.
           MOVE "K001" TO IX-K. MOVE SPACES TO IX-D.
           READ IX RECORD.
           DISPLAY "RND IX-D=" IX-D.
           CLOSE IX.
           GOBACK.
       END PROGRAM G2RD14.
      *>--- test
      *> id: g2_read_selection_fpi
      *> rules: [2002-GR-14.8.29.3-18]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR18 - the record a sequential READ selects
      *> from the file position indicator (FPI). Pins:
      *> OPT  GR18b: an optional input file not present: "the I-O
      *>      status value associated with file-name-1 is set to '10',
      *>      the at end condition exists" -> 10, AT END taken.
      *> SEQ  GR18c1 after OPEN, the first record ">= the FPI" (A);
      *>      GR18d after a READ, "greater than the FPI" (B).
      *> REL  relative file, records 9 and 10 only, RELATIVE KEY PIC 9.
      *>      GR18c1 selects record 9 (00, and by GR22 RK1 = 9); then
      *>      GR18d selects record 10, whose 2 significant digits exceed
      *>      the 1-digit relative key: "the I-O status value ... is set
      *>      to '14', the at end condition exists" -> 14, AT END taken.
      *> DUP  alternate key WITH DUPLICATES, written 1Z 2Z 3Z 4Y 5Y;
      *>      GR23 orders each set of duplicates as written. START = Z
      *>      then NEXT: GR18c1 -> 1; GR18e1a (next in the set) -> 2, 3;
      *>      GR18e1b: no key greater than Z -> DUPEND 10.
      *> PRV  START = Z, NEXT -> 1; PREVIOUS: no duplicate before 1, so
      *>      GR18e2b "the last record within the set of duplicates ...
      *>      whose key value is the first key value less than the FPI"
      *>      -> 5 (last of the Y set); GR18e2a -> 4; then nothing less
      *>      than Y -> PRVEND 10.
      *> NOP  GR18a: a failed random READ (invalid key, 23) leaves no
      *>      valid record position (GR15), so the next sequential READ
      *>      "is unsuccessful": 46 (§2002:9.1.12.6), not an at end, so
      *>      AT END is not taken (GR12).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD18.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL FO ASSIGN TO "g2rd18-absent.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS S1.
           SELECT FS ASSIGN TO "g2rd18s.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS S2.
           SELECT RW ASSIGN TO "g2rd18r.dat"
               ORGANIZATION RELATIVE ACCESS RANDOM
               RELATIVE KEY RK2 FILE STATUS S3.
           SELECT RR ASSIGN TO "g2rd18r.dat"
               ORGANIZATION RELATIVE ACCESS SEQUENTIAL
               RELATIVE KEY RK1 FILE STATUS S3.
           SELECT FI ASSIGN TO "g2rd18i.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY IK
               ALTERNATE RECORD KEY AK WITH DUPLICATES
               FILE STATUS S4.
       DATA DIVISION.
       FILE SECTION.
       FD FO.
       01 RO PIC X.
       FD FS.
       01 RS PIC X.
       FD RW.
       01 RWR PIC X.
       FD RR.
       01 RRR PIC X.
       FD FI.
       01 RI.
          05 IK PIC X.
          05 AK PIC X.
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 S3 PIC XX.
       01 S4 PIC XX.
       01 S5 PIC XX.
       01 RK2 PIC 99.
       01 RK1 PIC 9.
       01 I PIC 99.
       01 AE PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT FO.
           MOVE "N" TO AE.
           READ FO AT END MOVE "Y" TO AE END-READ.
           DISPLAY "OPT " S1 " " AE.
           CLOSE FO.
           OPEN OUTPUT FS.
           MOVE "A" TO RS. WRITE RS. MOVE "B" TO RS. WRITE RS.
           CLOSE FS.
           OPEN INPUT FS.
           READ FS. DISPLAY "SEQ " RS WITH NO ADVANCING.
           READ FS. DISPLAY " " RS.
           CLOSE FS.
           OPEN OUTPUT RW.
           PERFORM VARYING I FROM 9 BY 1 UNTIL I > 10
               MOVE I TO RK2 MOVE "X" TO RWR WRITE RWR
           END-PERFORM.
           CLOSE RW.
           OPEN INPUT RR.
           READ RR AT END DISPLAY "REL09 AT END" END-READ.
           DISPLAY "REL09 " S3 " " RK1.
           MOVE "N" TO AE.
           READ RR AT END MOVE "Y" TO AE END-READ.
           DISPLAY "REL10 " S3 " " AE.
           CLOSE RR.
           OPEN OUTPUT FI.
           MOVE "1Z" TO RI. WRITE RI.
           MOVE "2Z" TO RI. WRITE RI.
           MOVE "3Z" TO RI. WRITE RI.
           MOVE "4Y" TO RI. WRITE RI.
           MOVE "5Y" TO RI. WRITE RI.
           CLOSE FI.
           OPEN INPUT FI.
           MOVE "Z" TO AK.
           START FI KEY IS EQUAL TO AK.
           READ FI NEXT. DISPLAY "DUP " IK WITH NO ADVANCING.
           READ FI NEXT. DISPLAY " " IK WITH NO ADVANCING.
           READ FI NEXT. DISPLAY " " IK.
           READ FI NEXT AT END CONTINUE END-READ.
           DISPLAY "DUPEND " S4.
           MOVE "Z" TO AK.
           START FI KEY IS EQUAL TO AK.
           READ FI NEXT. DISPLAY "PRV " IK WITH NO ADVANCING.
           READ FI PREVIOUS. DISPLAY " " IK WITH NO ADVANCING.
           READ FI PREVIOUS. DISPLAY " " IK.
           READ FI PREVIOUS AT END CONTINUE END-READ.
           DISPLAY "PRVEND " S4.
           MOVE "9" TO IK.
           READ FI KEY IS IK INVALID KEY CONTINUE END-READ.
           MOVE S4 TO S5.
           MOVE "N" TO AE.
           READ FI NEXT AT END MOVE "Y" TO AE END-READ.
           DISPLAY "NOP " S5 " " S4 " " AE.
           CLOSE FI.
           GOBACK.
       END PROGRAM G2RD18.
      *>--- test
      *> id: g2_read_at_end_transfer
      *> rules: [2002-GR-14.8.29.3-21]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR21 - the at end condition, each arm:
      *> a) "is set to '10' to indicate the at end condition".
      *> b) AT END written, F has a USE procedure: imperative-stmt-1
      *>    runs ("AE 10"), "Any USE AFTER EXCEPTION procedure ... is
      *>    not executed" (no USE line), then control goes to the end
      *>    of the READ and NOT AT END is ignored (no NAE line).
      *> c) no AT END, F has a USE procedure: "that procedure is
      *>    executed. Control is then transferred to the end of the
      *>    READ statement" ("USE 10"); NOT AT END ignored.
      *> d) no AT END, G has no USE procedure: "control is transferred
      *>    to the end of the READ statement. The NOT AT END phrase is
      *>    ignored if it is specified" ("G=10", no NAE line).
      *> R1 is the control: a successful read runs NOT AT END and no
      *> USE procedure (§2002:9.1.12: none for successful completion).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD21.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g2rd21f.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS S.
           SELECT G ASSIGN TO "g2rd21g.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS T.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X.
       FD G.
       01 Q PIC X.
       WORKING-STORAGE SECTION.
       01 S PIC XX.
       01 T PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " S.
       END DECLARATIVES.
       M SECTION.
       MAIN.
           OPEN OUTPUT F. MOVE "A" TO R. WRITE R. CLOSE F.
           OPEN OUTPUT G. CLOSE G.
           OPEN INPUT F.
           READ F AT END DISPLAY "AE-WRONG"
                  NOT AT END DISPLAY "R1 " S END-READ.
           READ F AT END DISPLAY "AE " S
                  NOT AT END DISPLAY "NAE-WRONG" END-READ.
           DISPLAY "AFTER-B".
           CLOSE F.
           OPEN INPUT F.
           READ F.
           READ F NOT AT END DISPLAY "NAE-WRONG-C" END-READ.
           DISPLAY "AFTER-C".
           CLOSE F.
           OPEN INPUT G.
           READ G NOT AT END DISPLAY "NAE-WRONG-D" END-READ.
           DISPLAY "G=" T.
           DISPLAY "AFTER-D".
           CLOSE G.
           GOBACK.
       END PROGRAM G2RD21.
      *>--- test
      *> id: g2_read_self_lock_ignored
      *> rules: [2002-GR-14.8.29.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.3 GR7 - "If record locking is enabled for the
      *> file connector referenced by file-name-1 and the record
      *> identified for access by the general rules for the READ
      *> statement is locked by that file connector, the record lock is
      *> ignored and the READ operation proceeds as if the record were
      *> not locked." §2002:9.1.15: "A locked record may be re-accessed
      *> by the same file connector that holds the lock."
      *> Locking: §2002:12.3.4.8.3 GR4 AUTOMATIC - "Records are locked
      *> when any READ statement is executed"; GR7 MULTIPLE - "a file
      *> connector is permitted to have more than one record of a file
      *> locked". MULTIPLE is load-bearing: under single locking GR6
      *> ("Execution of any I-O statement except START releases any
      *> previously locked record") a re-read could not tell "ignored"
      *> from "released first". §2002:12.3.4.8.2 SR1 bars MULTIPLE on
      *> sequential organization or access, hence relative + RANDOM.
      *> R1 F1 reads record 1 and locks it: 00 R001.
      *> R2 F2 reads record 1: locked by another connector, so the
      *>    record operation conflict condition (§2002:14.8.29.3 GR8)
      *>    with no RETRY phrase: 51 (§2002:9.1.12.7). Proves the lock.
      *> R3 F1 reads record 2: 00 R002; record 1 stays locked.
      *> R4 F1 re-reads record 1: GR7, its own lock is ignored: 00
      *>    R001 (a 51 here would treat its own lock as foreign).
      *> R5 F2 is still refused 51: R4 ignored the lock, it did not
      *>    release it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FS ASSIGN TO "g2rd07.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST0.
           SELECT F1 ASSIGN TO "g2rd07.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               FILE STATUS IS ST1
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS.
           SELECT F2 ASSIGN TO "g2rd07.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               FILE STATUS IS ST2
               SHARING WITH ALL OTHER
               LOCK MODE IS AUTOMATIC WITH LOCK ON MULTIPLE RECORDS.
       DATA DIVISION.
       FILE SECTION.
       FD FS.
       01 S-REC PIC X(4).
       FD F1.
       01 R1-REC PIC X(4).
       FD F2.
       01 R2-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST0 PIC XX.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       01 K1  PIC 9(4).
       01 K2  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FS.
           MOVE "R001" TO S-REC.
           WRITE S-REC.
           MOVE "R002" TO S-REC.
           WRITE S-REC.
           CLOSE FS.
           OPEN INPUT F1.
           OPEN INPUT F2.
           MOVE 1 TO K1.
           READ F1.
           DISPLAY "R1=" ST1 " " R1-REC.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "R2=" ST2.
           MOVE 2 TO K1.
           READ F1.
           DISPLAY "R3=" ST1 " " R1-REC.
           MOVE 1 TO K1.
           READ F1.
           DISPLAY "R4=" ST1 " " R1-REC.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "R5=" ST2.
           CLOSE F1.
           CLOSE F2.
           GOBACK.
       END PROGRAM G2RD07.
      *>--- test
      *> id: g2rd01_read_into_own_record_area
      *> rules: [2002-SR-14.8.29.2-2]
      *> portable: unverified
      *>---
      *> §2002:14.8.29.2 SR2 - "The storage area associated with
      *>   identifier-1 and the record area associated with file-name-1
      *>   shall not be the same storage area."
      *> §2002:14.8.29.3 GR3 - the records of one file "automatically
      *>   share the same record area in storage": R2, the SECOND
      *>   record of G2F, is G2F's record area as much as R1 is, so
      *>   READ G2F INTO R2 is refused at the READ line. (The INTO
      *>   phrase itself is allowed here by §2002:14.8.29.2 SR1 b: R1,
      *>   R2 and the receiver are all alphanumeric elementary items,
      *>   so the only rule the statement breaks is SR2.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2F ASSIGN TO "G2RD01.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G2F.
       01  R1 PIC X(4).
       01  R2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT G2F
           READ G2F INTO R2
               AT END DISPLAY "EOF"
           END-READ
           CLOSE G2F
           STOP RUN.
