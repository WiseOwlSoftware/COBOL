*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb140_close_lock
*> rules: [GR-14.9.6.4-1]
*> accept: [2014]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140CL.
      *> kb/Work PB140 - ISO 14.9.6.4 GR1: a CLOSE of a not-open file is
      *> UNSUCCESSFUL ('42'), and an unsuccessful CLOSE WITH LOCK performs
      *> none of its closing actions - the later OPEN succeeds ('00',
      *> never the poisoned '38'). A SUCCESSFUL CLOSE WITH LOCK does lock:
      *> the reopen is '38'. (CLOSE ... WITH LOCK is legal through 2014.)
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb140cl.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           CLOSE S WITH LOCK
           DISPLAY "CWL42=" WS-ST
           OPEN OUTPUT S
           DISPLAY "OPEN1=" WS-ST
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S WITH LOCK
           DISPLAY "CWL00=" WS-ST
           OPEN INPUT S
           DISPLAY "OPEN38=" WS-ST
           GOBACK.
END PROGRAM PB140CL.
*>--- test
*> id: pb141_report_not_terminated
*> rules: [GR-14.9.6.4-5]
*> accept: [2023]
*> portable: unverified
*>---
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141RT.
      *> kb/Work PB141 - ISO 14.9.6.4 GR5: closing a report file while an
      *> associated report is INITIATEd and not TERMINATEd completes the
      *> CLOSE and sets EC-REPORT-NOT-TERMINATED to exist (nonfatal). The
      *> EC was catalogued and never raised anywhere.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb141rt.rpt"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           CLOSE RPT
           DISPLAY "CLOSE=" WS-ST " ES=" FUNCTION EXCEPTION-STATUS
           GOBACK.
END PROGRAM PB141RT.
*>--- test
*> id: pb3102_report_not_terminated_with_location
*> rules: [GR-14.9.6.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3102 - ISO 14.9.6.4 GR5: closing a report file while an associated report is INITIATEd and not
      *> TERMINATEd completes the CLOSE and sets EC-REPORT-NOT-TERMINATED to exist (nonfatal). With the LOCATION
      *> option on the TURN directive, 7.3.25.4 GR7 makes "all information necessary to identify a source statement"
      *> available, so 15.32.3 rule 2 returns "the name of the statement that caused the exception condition" (Table 12's
      *> 'Statement name' column - CLOSE), 63 characters left-justified and space-filled, and 15.30.3 rule 2 returns
      *> the location "element-name; paragraph-name; line-identifier".
      *>
      *> THE DEFECT: the CLOSE statement never named EC-REPORT-NOT-TERMINATED among the exception-names it can raise (the
      *> SequentialIoBinder decided the check on its own), so the statement carried no ambient (statement, location)
      *> context and both functions answered spaces. The condition itself WAS raised (the pb141 golden), which is why
      *> the omission was invisible without WITH LOCATION.
       >>TURN EC-REPORT-NOT-TERMINATED CHECKING ON WITH LOCATION
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3102RT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb3102rt.rpt"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-SRC PIC 99 VALUE 7.
       REPORT SECTION.
       RD R-1
           PAGE LIMIT IS 10 LINES HEADING 1 FIRST DETAIL 2.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 99 SOURCE IS WS-SRC.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT RPT
           INITIATE R-1
           CLOSE RPT
           DISPLAY "CLOSE=" WS-ST
           DISPLAY "ES=[" FUNCTION EXCEPTION-STATUS "]"
           DISPLAY "STMT=[" FUNCTION EXCEPTION-STATEMENT "]"
           DISPLAY "LOC=[" FUNCTION EXCEPTION-LOCATION "]"
           GOBACK.
END PROGRAM PB3102RT.
*>--- test
*> id: pb235_close_unit_locks
*> rules: [GR-14.9.6.4-9, DOC-A.1-24, GR-9.1.16-p5]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB235CUL.
      *> kb/Work PB235 - ISO 14.9.6.4 GR9 against Table 14 symbol e. GR9
      *> carries NO "without the UNIT phrase" qualifier -
      *>   "Except when the file is specified in an APPLY COMMIT clause,
      *>    the file lock and any record locks associated with the file
      *>    connector referenced by file-name-1 are released by the
      *>    execution of the CLOSE statement."
      *> - so the question this golden settles is whether CLOSE ... UNIT
      *> releases them. DERIVED ANSWER: NO.
      *>
      *> 1. GR3's Table 14 gives CLOSE UNIT on a Non-unit physical file
      *>    the single symbol e, NOT symbol c ("Close file"). Symbol e on
      *>    non-unit media reads: "Execution of this statement is
      *>    considered successful. The file remains in the open mode, the
      *>    file position indicator is unchanged, the I-O status
      *>    indicator for the file connector is set to '07', and no other
      *>    action takes place." A lock release IS another action.
      *> 2. The same holds on the unit media GR2 (b)/(c) describe, where
      *>    symbol e performs a UNIT SWAP and the connector keeps reading
      *>    - a connector that released its own file lock mid-file would
      *>    arbitrate against nothing.
      *> 3. 9.1.16 states the record-lock half as "all record locks
      *>    established for a file are released by the execution of an
      *>    explicit or implicit CLOSE statement FOR THE FILE", and
      *>    Table 14's own vocabulary separates symbol c "Close file"
      *>    from symbol e "Close unit".
      *> So GR9's release rides symbol c, i.e. every CLOSE format except
      *> the two UNIT rows. The plain CLOSE below must release both locks
      *> and the CLOSE ... UNIT must release neither.
      *>
      *> GR9's APPLY COMMIT carve-out is not exercised here: no clause
      *> names these files. A sequential file's carve-out is the kept
      *> handle of the transaction journal (kb/Work PB3340), a keyed
      *> file's the keyed store engine's (kb/Work PB3480).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "pb235cul.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "pb235cul.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "pb235cul.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-X ASSIGN TO "pb235cux.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS X-ST
               SHARING WITH NO OTHER.
           SELECT F-Y ASSIGN TO "pb235cux.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS Y-ST
               SHARING WITH NO OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(5).
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-X.
       01 X-REC PIC X(5).
       FD F-Y.
       01 Y-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-ST PIC XX.
       01 A-ST    PIC XX.
       01 B-ST    PIC XX.
       01 X-ST    PIC XX.
       01 Y-ST    PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           PERFORM SEED-BOTH
           PERFORM RECORD-LOCK-HALF
           PERFORM FILE-LOCK-HALF
           GOBACK.

       SEED-BOTH.
           OPEN OUTPUT F-SEED
           MOVE "RRRRR" TO SEED-REC
           WRITE SEED-REC
           CLOSE F-SEED
           OPEN OUTPUT F-X
           MOVE "XXXXX" TO X-REC
           WRITE X-REC
           CLOSE F-X.

      *> The RECORD-lock half. A holds a manual record lock; 9.1.16 says
      *> "While locked by a given file connector, a record is not
      *> accessible to another file connector", so B's READ of the same
      *> record answers '51' (9.1.13.8 item 1) while it is held.
       RECORD-LOCK-HALF.
           OPEN INPUT F-A
           OPEN INPUT F-B
           READ F-A WITH LOCK AT END CONTINUE END-READ
           DISPLAY "A-LOCKS=" A-ST
           READ F-B AT END CONTINUE END-READ
           DISPLAY "B-BLOCKED=" B-ST
      *> Symbol e, "no other action takes place": the record lock stays.
           CLOSE F-A UNIT
           DISPLAY "A-UNIT=" A-ST
           READ F-B AT END CONTINUE END-READ
           DISPLAY "B-STILL-BLOCKED=" B-ST
      *> Symbol c: GR9 / 9.1.16 release it now.
           CLOSE F-A
           DISPLAY "A-CLOSE=" A-ST
           READ F-B AT END CONTINUE END-READ
           DISPLAY "B-FREED=" B-ST " " B-REC
           CLOSE F-B.

      *> The FILE-lock half, over a SHARING WITH NO OTHER pair: while X
      *> holds the file, Y's OPEN is refused '61' (9.1.13.9 item 1).
       FILE-LOCK-HALF.
           OPEN INPUT F-X
           DISPLAY "X-OPEN=" X-ST
           OPEN INPUT F-Y
           DISPLAY "Y-BLOCKED=" Y-ST
           CLOSE F-X UNIT
           DISPLAY "X-UNIT=" X-ST
           OPEN INPUT F-Y
           DISPLAY "Y-STILL-BLOCKED=" Y-ST
           CLOSE F-X
           DISPLAY "X-CLOSE=" X-ST
           OPEN INPUT F-Y
           DISPLAY "Y-FREED=" Y-ST
      *> 14.9.6.4 GR1: the file connector is no longer open, so this
      *> CLOSE is unsuccessful ('42') and performs none of the closing
      *> actions - including GR9's release, which is why Y keeps the
      *> file it just took.
           CLOSE F-X
           DISPLAY "X-AGAIN=" X-ST
           CLOSE F-Y
           DISPLAY "Y-CLOSE=" Y-ST.
END PROGRAM PB235CUL.
*>--- test
*> id: file_sharing_seq
*> rules: [GR-14.9.6.4-9, GR-14.9.30.4-12, GR-14.9.35.4-5, GR-14.9.47.4-1, FMT-14.9.47.2, DOC-A.1-109, GR-9.1.16-p4, GR-9.1.16-p5]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FSSEQP10FL.
      *> P10 Step 8: record locking on the SEQUENTIAL organization (ISO
      *> 9.1.16 applies to every organization; the READ/REWRITE/WRITE lock
      *> rules 14.9.30 GR7-GR12 / 14.9.35 GR11-GR12 / 14.9.51 GR10-GR11 are
      *> ALL-FORMATS rules). A sequential record's lock identity is its
      *> ordinal position. Exercised: WITH LOCK read -> the other
      *> connector's READ is 51 (FPI unchanged, GR10a); RETRY n TIMES;
      *> IGNORING LOCK; the 43 REWRITE precondition after a conflicted
      *> READ; UNLOCK; the GR11a single-lock auto-release; REWRITE WITH
      *> LOCK (GR12c) blocking another connector's REWRITE (51 + RETRY);
      *> WRITE ... WITH LOCK on an EXTEND connector locking the appended
      *> ordinal (GR11); RETRY FOREVER deadlock-bailing to 52.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-SEED ASSIGN TO "shareseq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SEED-ST.
           SELECT F-A ASSIGN TO "shareseq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS A-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-B ASSIGN TO "shareseq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS B-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-C ASSIGN TO "shareseq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS C-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-D ASSIGN TO "shareseq.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS D-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
       DATA DIVISION.
       FILE SECTION.
       FD F-SEED.
       01 SEED-REC PIC X(5).
       FD F-A.
       01 A-REC PIC X(5).
       FD F-B.
       01 B-REC PIC X(5).
       FD F-C.
       01 C-REC PIC X(5).
       FD F-D.
       01 D-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 SEED-ST PIC XX.
       01 A-ST    PIC XX.
       01 B-ST    PIC XX.
       01 C-ST    PIC XX.
       01 D-ST    PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Seed three records through an ordinary (non-sharing) connector.
           OPEN OUTPUT F-SEED.
           MOVE "AAAAA" TO SEED-REC. WRITE SEED-REC.
           MOVE "BBBBB" TO SEED-REC. WRITE SEED-REC.
           MOVE "CCCCC" TO SEED-REC. WRITE SEED-REC.
           CLOSE F-SEED.
      *> Two sharing I-O connectors (ALL OTHER + ALL OTHER: no conflict).
           OPEN I-O F-A. DISPLAY "OPEN-A=" A-ST.
           OPEN I-O F-B. DISPLAY "OPEN-B=" B-ST.
      *> A reads record 1 and locks it (MANUAL + WITH LOCK, GR11d).
           READ F-A WITH LOCK. DISPLAY "READA1=" A-ST " " A-REC.
      *> B's READ of record 1 is blocked by A's lock -> 51 (GR9);
      *> the pre-read check leaves B's position unchanged (GR10a).
           READ F-B. DISPLAY "READB1=" B-ST.
      *> B retries; A cannot release mid single-thread -> still 51.
           READ F-B RETRY 2 TIMES. DISPLAY "RETRYB=" B-ST.
      *> B ignores the lock and reads record 1 (GR12).
           READ F-B IGNORING LOCK. DISPLAY "IGNB=" B-ST " " B-REC.
      *> B reads record 2 WITH LOCK.
           READ F-B WITH LOCK. DISPLAY "READB2=" B-ST " " B-REC.
      *> A's next READ targets record 2, locked by B -> 51.
           READ F-A. DISPLAY "READA2=" A-ST.
      *> A's REWRITE after that UNSUCCESSFUL READ is 43 (14.9.35 GR5).
           REWRITE A-REC FROM "XXXXX". DISPLAY "REW43=" A-ST.
      *> B releases its lock; A's READ of record 2 now succeeds, and the
      *> single-lock discipline auto-releases A's lock on record 1 (GR11a).
           UNLOCK F-B RECORD. DISPLAY "UNLB=" B-ST.
           READ F-A. DISPLAY "READA3=" A-ST " " A-REC.
      *> A rewrites record 2 WITH LOCK (GR12c: the lock is set at
      *> completion). B's REWRITE follows B's UNLOCK, not a successful
      *> READ, so it is '43' (14.9.35.4 GR5, tested before GR11's lock
      *> check '51'; DOC-A.1-104 (2)): the connector names no record
      *> to conflict on. RETRY re-executes it: '43' again, no lock wait.
      *> (The '51' of a sequential REWRITE after a READ is pb1563's J6
      *> and the PermanentErrorOutranksRecordLockTests unit witness.)
           REWRITE A-REC FROM "MMMMM" WITH LOCK. DISPLAY "REWA=" A-ST.
           REWRITE B-REC FROM "ZZZZZ". DISPLAY "REWBU43=" B-ST.
           REWRITE B-REC FROM "ZZZZZ" RETRY 2 TIMES.
           DISPLAY "REWBRT=" B-ST.
      *> A unlocks; B's re-executed REWRITE is '43' (9.1.13.7 3) - the
      *> intervening UNSUCCESSFUL REWRITE was the last executed
      *> I-O statement, not a successful READ, and the setter chokepoint
      *> drops the gate on EVERY outcome (kb/Work PB140; a program must
      *> re-READ to land it). Record 2 keeps A's MMMMM.
           UNLOCK F-A. DISPLAY "UNLA=" A-ST.
           REWRITE B-REC FROM "ZZZZZ". DISPLAY "REWB=" B-ST.
           CLOSE F-A.
           CLOSE F-B.
      *> A fresh reader proves the on-disk content.
           OPEN INPUT F-D. DISPLAY "OPEN-D=" D-ST.
           READ F-D. DISPLAY "D1=" D-REC.
           READ F-D. DISPLAY "D2=" D-REC.
           READ F-D. DISPLAY "D3=" D-REC.
      *> An EXTEND connector appends record 4 WITH LOCK (GR11: the lock is
      *> set on the record written; the appended ordinal continues the
      *> file's numbering). D's READ of ordinal 4 is 51 BEFORE any
      *> physical read; RETRY FOREVER deadlock-bails to 52 (14.7.9).
           OPEN EXTEND F-C. DISPLAY "OPEN-C=" C-ST.
           WRITE C-REC FROM "DDDDD" WITH LOCK. DISPLAY "WRC=" C-ST.
           READ F-D. DISPLAY "READD4=" D-ST.
           READ F-D RETRY FOREVER. DISPLAY "READD5=" D-ST.
      *> CLOSE releases C's locks (9.1.16); D then reads the new record.
           CLOSE F-C.
           READ F-D. DISPLAY "D4=" D-ST " " D-REC.
           CLOSE F-D.
           GOBACK.
END PROGRAM FSSEQP10FL.
*>--- test
*> id: pb140-close-norewind-indexed
*> rules: [SR-14.9.6.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.6.3 SR1: WITH NO REWIND on an indexed-organization file
      *> (kb/Work PB140; the WITH LOCK phrase alone is unrestricted).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140N5.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I ASSIGN TO "i.dat"
               ORGANIZATION INDEXED RECORD KEY IK.
       DATA DIVISION.
       FILE SECTION.
       FD I.
       01 I-REC.
          02 IK PIC X(4).
          02 IV PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE I WITH NO REWIND
           STOP RUN.
*>--- test
*> id: pb140-close-reel-relative
*> rules: [SR-14.9.6.3-1]
*> portable: unverified
*>---
      *> ISO 14.9.6.3 SR1: the NO REWIND, REEL and UNIT phrases may be used
      *> only with files of sequential organization (kb/Work PB140: the old
      *> acceptance degraded to a stale FILE STATUS value at run time).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB140N4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "r.dat"
               ORGANIZATION RELATIVE ACCESS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD R.
       01 R-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           CLOSE R UNIT
           STOP RUN.
