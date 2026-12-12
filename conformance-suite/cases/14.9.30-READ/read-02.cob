      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb6527_read_previous_after_start_seq
      *> rules: [GR-14.9.30.4-21, SR-14.9.41.3-2]
      *> accept: [2002]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO §2023:14.9.30.4 GR21, "When the file is a sequential file",
      *> rule b: a file position indicator established by a prior
      *> successful OPEN or START statement selects the record it
      *> names "regardless of whether NEXT or PREVIOUS is specified"
      *> (kb/Work PB6527). §2023:14.9.41.3 SR2 admits START FIRST/LAST
      *> on a sequential file. Five records R1..R5 are written.
      *> The values below are read off the general rules:
      *>   START LAST selects record 5, so READ PREVIOUS delivers R5
      *>   (rule b), and the next READ PREVIOUS, now after a READ,
      *>   delivers the record whose number is less: R4 (rule c).
      *>   START FIRST selects record 1, so READ PREVIOUS delivers R1
      *>   (rule b) and READ NEXT then delivers R2 (rule c).
      *>   READ PREVIOUS then delivers R1 (rule c) and one more READ
      *>   PREVIOUS finds no record numbered below 1: rule e, the at
      *>   end condition, I-O status '10' (GR24 a).
      *>   START LAST then READ NEXT delivers R5 (rule b), and the next
      *>   READ NEXT is at end: '10'.
      *>   On an empty file START LAST finds no record: the invalid key
      *>   condition, '23' (§2023:14.9.41.4 GR21), and the READ PREVIOUS
      *>   after that unsuccessful START is unsuccessful with '46'
      *>   (GR21's opening sentence); it is not the at end condition.
      *> Every other statement succeeds: I-O status '00'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6527RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQF ASSIGN TO "pb6527rp.dat"
               ORGANIZATION SEQUENTIAL ACCESS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT EMPF ASSIGN TO "pb6527rpe.dat"
               ORGANIZATION SEQUENTIAL ACCESS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SEQF.
       01 SEQ-REC PIC X(4).
       FD EMPF.
       01 EMP-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9.
       PROCEDURE DIVISION.
           OPEN OUTPUT SEQF
           PERFORM VARYING N FROM 1 BY 1 UNTIL N > 5
               MOVE SPACES TO SEQ-REC
               STRING "R" N DELIMITED BY SIZE INTO SEQ-REC
               WRITE SEQ-REC
           END-PERFORM
           CLOSE SEQF
           OPEN INPUT SEQF
           START SEQF LAST
           DISPLAY "START LAST " FS
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           START SEQF FIRST
           READ SEQF PREVIOUS
           DISPLAY "FIRST PREV " FS " " SEQ-REC
           READ SEQF NEXT
           DISPLAY "NEXT " FS " " SEQ-REC
           READ SEQF PREVIOUS
           DISPLAY "PREV " FS " " SEQ-REC
           READ SEQF PREVIOUS AT END DISPLAY "AT END " FS
           END-READ
           START SEQF LAST
           READ SEQF NEXT
           DISPLAY "LAST NEXT " FS " " SEQ-REC
           READ SEQF NEXT AT END DISPLAY "AT END " FS
           END-READ
           CLOSE SEQF
           OPEN OUTPUT EMPF
           CLOSE EMPF
           OPEN INPUT EMPF
           START EMPF LAST INVALID KEY DISPLAY "INVALID " FS
           END-START
           READ EMPF PREVIOUS AT END DISPLAY "AT END"
           END-READ
           DISPLAY "EMPTY PREV " FS
           CLOSE EMPF
           GOBACK.
       END PROGRAM PB6527RP.
      *>--- test
      *> id: l1_read_at_end_ec
      *> rules: [GR-14.9.30.4-24]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR24a — "The I-O status of the file connector
      *> associated with file-name-1 is set to '10' to indicate the at
      *> end condition, and, if enabled, the EC-I-O-AT-END exception
      *> condition is set to exist."
      *> The two conjuncts are independent, and the SECOND is the one
      *> only this golden reaches: GR24 c) makes a written AT END phrase
      *> suppress "any other applicable exception processing
      *> statements", but a) sets the exception condition BEFORE c) is
      *> reached ("the following occurs IN THE ORDER SPECIFIED"), so the
      *> condition exists even though nothing handles it.  §2023:9.1.13.1
      *> supplies the status-to-condition correspondence for the '1x'
      *> family.  §2023:15.33.1: "The EXCEPTION-STATUS function returns an
      *> alphanumeric value that is the exception-name associated with
      *> the last exception status" — the observable for "set to exist".
      *> An implementation that set the EC only on the declarative path
      *> — i.e. after the GR24 c) short-circuit — would print two blank
      *> or stale EC lines here while still passing every status check.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD24B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rd24e.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
      *> A successful read: status '00' raises no exception condition
      *> (§2023:9.1.13.1 - only a non-zero second digit is EC-I-O-WARNING).
           READ F AT END DISPLAY "R1-ATEND" END-READ.
           DISPLAY "R1=" F-ST.
      *> The at end read WITH the AT END phrase: GR24 a) sets the
      *> condition, GR24 c) transfers to imperative-statement-1.
           READ F
               AT END
                   DISPLAY "R2=" F-ST
                   DISPLAY "EC=" FUNCTION EXCEPTION-STATUS
           END-READ.
      *> The condition is still the last one set after the statement.
           DISPLAY "AFTER=" FUNCTION EXCEPTION-STATUS.
           CLOSE F.
           GOBACK.
       END PROGRAM L1RD24B.
      *>--- test
      *> id: l1_read_at_end_transfer
      *> rules: [GR-14.9.30.4-24]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR24 — what happens, in the order specified,
      *> when the at end condition exists during a READ.
      *> a) "The I-O status ... is set to '10' to indicate the at end
      *>    condition" (the EC half of a) is pinned by the companion
      *>    golden l1_read_at_end_ec).
      *> c) "If the AT END phrase is specified in the READ statement
      *>    causing the condition, control is transferred to
      *>    imperative-statement-1.  Any other applicable exception
      *>    processing statements are not executed."
      *> d) "If the AT END phrase is not specified in the input-output
      *>    statement, any applicable at end exception processing
      *>    statements are executed."
      *> A USE AFTER STANDARD ERROR declarative per file stands in for
      *> "exception processing statements" (§2023:9.1.12 GR2); its DISPLAY
      *> is the observable for whether they ran.
      *>
      *> LEG A (file F, AT END written).  A2 is the at end read: the
      *> imperative runs ("A2-ATEND=10", GR24 c first sentence) and NO
      *> "DF=" line may appear (c second sentence).  A3 proves that
      *> silence is meaningful rather than a dead declarative: the READ
      *> after an unsuccessful one is '46' (GR21 first sentence), which
      *> is NOT the at end family, so the AT END phrase does not cover
      *> it and the SAME declarative fires — "DF=46" with no
      *> "A3-ATEND".  A3 is also GR24 b)'s only observable: the file
      *> position indicator now designates no next or previous logical
      *> record, and the following sequential READ is unsuccessful.
      *> LEG B (file G, no AT END phrase).  B2 is the at end read: the
      *> declarative runs — "DG=10" — per GR24 d).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RD24A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rd24f.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS F-ST.
           SELECT G ASSIGN TO "l1rd24g.dat"
               ORGANIZATION IS SEQUENTIAL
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
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-F-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       ERR-F-PARA.
           DISPLAY "DF=" F-ST.
       ERR-G-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON G.
       ERR-G-PARA.
           DISPLAY "DG=" G-ST.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "AAAA" TO F-REC.
           WRITE F-REC.
           CLOSE F.
           OPEN OUTPUT G.
           MOVE "BBBB" TO G-REC.
           WRITE G-REC.
           CLOSE G.
      *> LEG A - the AT END phrase is written (GR24 c).
           OPEN INPUT F.
           READ F AT END DISPLAY "A1-ATEND" END-READ.
           DISPLAY "A1=" F-ST " " F-REC.
           READ F AT END DISPLAY "A2-ATEND=" F-ST END-READ.
           DISPLAY "A2=" F-ST.
           READ F AT END DISPLAY "A3-ATEND" END-READ.
           DISPLAY "A3=" F-ST.
           CLOSE F.
      *> LEG B - no AT END phrase (GR24 d).
           OPEN INPUT G.
           READ G.
           DISPLAY "B1=" G-ST " " G-REC.
           READ G.
           DISPLAY "B2=" G-ST.
           CLOSE G.
           GOBACK.
       END PROGRAM L1RD24A.
      *>--- test
      *> id: pb5076-read-indexed-without-phrase-85
      *> rules: [GR-14.9.30.4-24]
      *> portable: unverified
      *>---
      *> kb/Work PB5076 - 1985:IX.4.5.3 SR7: "The INVALID KEY phrase or the AT END phrase must be specified if no applicable USE AFTER
      *>   STANDARD EXCEPTION procedure is specified for file-name-1." (cite.py: OK). XF is indexed in sequential access, the program
      *>   has no declaratives, and the READ names neither phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076N2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5076N2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT XF.
           READ XF.
           CLOSE XF.
           STOP RUN.
      *>--- test
      *> id: pb5076-read-sequential-without-at-end-85
      *> rules: [GR-14.9.30.4-24]
      *> portable: unverified
      *>---
      *> kb/Work PB5076 - 1985:VII.4.4.3 SR2: "The AT END phrase must be specified if no applicable USE AFTER STANDARD EXCEPTION
      *>   procedure is specified for file-name-1." (cite.py: OK). The program has no declaratives, so no procedure applies to SF and the
      *>   READ names no AT END. COBOL-2002 and later print no such rule (2023:14.9.30.4 GR24 d)).
      *>   conformance:pb5076_sequential_read_without_at_end_covered_by_use is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5076N1.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT SF.
           READ SF.
           CLOSE SF.
           STOP RUN.
      *>--- test
      *> id: pb5076_sequential_read_without_at_end_covered_by_use
      *> rules: [GR-14.9.30.4-24]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5076 - the LEGAL side of 1985:VII.4.4.3 SR2 ("The AT END phrase must be specified if no applicable USE AFTER STANDARD
      *>   EXCEPTION procedure is specified for file-name-1", cite.py: OK): a USE AFTER STANDARD EXCEPTION procedure ON SF is applicable,
      *>   so the READs name no AT END. conformance:negative/pb5076-read-sequential-without-at-end-85 is the refused side.
      *> DERIVATION. The first READ succeeds (status 00, no exception, the declarative does not run): SREC = ABCD, HITS 0.
      *>   The second READ finds no record (status 10, the at end condition); with no AT END phrase the applicable USE procedure is
      *>   executed (1985:VII.4.4.4 GR3 b: "Any applicable USE AFTER EXCEPTION procedure is executed"; 2023:14.9.30.4 GR24 d)), HITS 1,
      *>   and control returns to the DISPLAY, which shows the status 10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "PB5076P1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS   PIC XX.
       01  HITS PIC 9 VALUE 0.
       01  HITS-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SF-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SF.
       SF-USE-P.
           ADD 1 TO HITS.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCD" TO SREC.
           WRITE SREC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF.
           MOVE HITS TO HITS-E
           DISPLAY "FIRST " SREC " " FS " " HITS-E.
           READ SF.
           MOVE HITS TO HITS-E
           DISPLAY "SECOND " FS " " HITS-E.
           CLOSE SF.
           EXIT PROGRAM.
       END PROGRAM PB5076P1.
      *>--- test
      *> id: pb5413-use-extend-dynamic-read-85
      *> rules: [GR-14.9.30.4-24]
      *> portable: unverified
      *>---
      *> kb/Work PB5413 - 1985:IX.4.5.3 SR7: "The INVALID KEY phrase or the AT END phrase must be specified if no applicable USE AFTER
      *>   STANDARD EXCEPTION procedure is specified for file-name-1." (cite.py: OK). XF is indexed in DYNAMIC access; its only
      *>   declarative is USE ... ON EXTEND, which runs "for any file open in the extend mode" (1985:VIII.4.8.4 GR5, cite.py: OK), and
      *>   "The EXTEND phrase must only be used for files in the sequential access mode" (1985:IX.4.4.3 SR1, cite.py: OK), so it is
      *>   never applicable to XF and the READ with no phrase is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5413N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5413N1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       U1-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN I-O XF.
           READ XF.
           CLOSE XF.
           STOP RUN.
      *>--- test
      *> id: pb5413_use_extend_covers_sequential_access_file
      *> rules: [GR-14.9.30.4-24]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5413 - the LEGAL side of 1985:IX.4.9.3 SR3 ("The INVALID KEY phrase must be specified if an applicable USE AFTER
      *>   STANDARD EXCEPTION procedure is not specified for the associated file-name", cite.py: OK). XF is indexed in SEQUENTIAL
      *>   access, so it can be open in the extend mode (1985:IX.4.4.3 SR1) and the USE ... ON EXTEND procedure is applicable to it
      *>   (1985:VIII.4.8.4 GR5): the WRITE names no INVALID KEY.
      *>   conformance:negative/pb5413-use-extend-dynamic-read-85 is the refused side (a dynamic-access file).
      *> DERIVATION. OPEN OUTPUT, WRITE key BB (status 00), CLOSE. OPEN EXTEND, WRITE key AA: a sequentially accessed indexed file
      *>   needs ascending record key values (the I-O status 21 sequence error, 1985:IX.1.3.4, cite.py: OK), so the WRITE fails with status 21;
      *>   with no INVALID KEY phrase the applicable USE ON EXTEND procedure is executed: HITS 1. Control returns after the WRITE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5413P1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5413P1.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS   PIC XX.
       01  HITS PIC 9 VALUE 0.
       01  HITS-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON EXTEND.
       U1-P.
           ADD 1 TO HITS.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           MOVE "BBxx" TO XREC.
           WRITE XREC.
           CLOSE XF.
           OPEN EXTEND XF.
           MOVE "AAyy" TO XREC.
           WRITE XREC.
           MOVE HITS TO HITS-E
           DISPLAY "EXTEND " FS " " HITS-E.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM PB5413P1.
      *>--- test
      *> id: pb5076_keyed_statements_without_phrases_covered_by_use_io
      *> rules: [GR-14.9.30.4-24, GR-14.9.51.4-29, GR-14.9.35.4-19, GR-14.9.10.4-3, GR-14.9.41.4-5]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5076 - the LEGAL side of the keyed arms of the mandatory-phrase rule (1985:IX.4.5.3 SR7, IX.4.9.3 SR3, IX.4.6.3 SR3,
      *>   IX.4.3.3 SR2, IX.4.7.3 SR3; cite.py: OK). A USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O is applicable to every verb of a file open
      *>   I-O (1985:VII.4.6.4 GR5 d), so no statement below names INVALID KEY or AT END.
      *> DERIVATION. Three records A1x1, B2y2, C3z3 are written. READ with key B2 returns B2y2. REWRITE stores B2QQ. DELETE with key A1
      *>   removes A1x1. START at key B2 positions on B2QQ; READ NEXT returns B2QQ, then C3z3. No operation raises an exception, so the
      *>   declarative never runs and the status is 00. conformance:negative/pb5076-write-without-invalid-key-85 and its five siblings are the
      *>   refused side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5076P2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB5076P2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  XF.
       01  XREC.
           05  XK  PIC X(2).
           05  XD  PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS   PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       XF-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       XF-USE-P.
           DISPLAY "USE RAN " FS.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT XF.
           CLOSE XF.
           OPEN I-O XF.
           MOVE "A1x1" TO XREC.
           WRITE XREC.
           MOVE "B2y2" TO XREC.
           WRITE XREC.
           MOVE "C3z3" TO XREC.
           WRITE XREC.
           MOVE "B2" TO XK.
           READ XF.
           DISPLAY "READ " XREC.
           MOVE "QQ" TO XD.
           REWRITE XREC.
           MOVE "A1" TO XK.
           DELETE XF RECORD.
           MOVE "B2" TO XK.
           START XF KEY IS EQUAL TO XK.
           READ XF NEXT.
           DISPLAY "NEXT " XREC.
           READ XF NEXT.
           DISPLAY "NEXT " XREC.
           DISPLAY "FS " FS.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM PB5076P2.
      *>--- test
      *> id: pb2693_dup_orders_survive_close
      *> rules: [GR-14.9.30.4-26, GR-14.9.35.4-24]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB2693 (and PB701) - EVERY ALTERNATE KEY'S DUPLICATE ORDER
      *> SURVIVES THE CLOSE, even when no single order of the records could
      *> carry them all.
      *>
      *> 14.9.30.4 GR26: "records having the same duplicate value in an
      *> alternate record key that is the key of reference are made
      *> available in the same order ... in which they are released by
      *> execution of WRITE statements, or by execution of REWRITE
      *> statements that create such duplicate values".
      *> 14.9.35.4 GR24 a): an alternate key a REWRITE does
      *> not change keeps its order; b): a changed one makes the record "last
      *> within the set of duplicate records".
      *>
      *> Expected values: 01 and 02 are released in that order with R-A1 =
      *> "AA" and R-A2 = "PP". REWRITE 01 with R-A1 = "BB" (b): it leaves the
      *> AA set), then with R-A1 = "AA" again (b): it re-enters the AA set
      *> LAST); R-A2 never changes (a)). So under R-A1 the AA set is 02, 01
      *> and under R-A2 the PP set is 01, 02 - two orders no single sequence
      *> of the two records can hold. After CLOSE and OPEN INPUT each walk
      *> (START at the key, READ NEXT through the set) still yields them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2693DOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb2693doc.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-A1 WITH DUPLICATES
               ALTERNATE RECORD KEY IS R-A2 WITH DUPLICATES
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-A1  PIC X(2).
          05 R-A2  PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       01 WS-SET PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01AAPP" TO R.
           WRITE R INVALID KEY CONTINUE END-WRITE
           .
           MOVE "02AAPP" TO R.
           WRITE R INVALID KEY CONTINUE END-WRITE
           .
           CLOSE F.
           OPEN I-O F.
           MOVE "01" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "READ-INV" END-READ.
           MOVE "BB" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "RW1-INV" END-REWRITE.
           MOVE "AA" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "RW2-INV" END-REWRITE.
           DISPLAY "RW=" F-ST.
           CLOSE F.
           OPEN INPUT F.
           MOVE "AA" TO R-A1.
           START F KEY IS EQUAL TO R-A1
               INVALID KEY DISPLAY "START-A1-INV"
           END-START.
           MOVE "AA" TO WS-SET.
           DISPLAY "A1:" WITH NO ADVANCING.
           PERFORM WALK-A1.
           MOVE "PP" TO R-A2.
           START F KEY IS EQUAL TO R-A2
               INVALID KEY DISPLAY "START-A2-INV"
           END-START.
           MOVE "PP" TO WS-SET.
           DISPLAY "A2:" WITH NO ADVANCING.
           PERFORM WALK-A2.
           CLOSE F.
           EXIT PROGRAM.
       WALK-A1.
           READ F NEXT RECORD AT END MOVE SPACES TO R END-READ.
           PERFORM UNTIL R-A1 NOT = WS-SET
               DISPLAY " " R-KEY WITH NO ADVANCING
               READ F NEXT RECORD AT END MOVE SPACES TO R END-READ
           END-PERFORM.
           DISPLAY " ".
       WALK-A2.
           READ F NEXT RECORD AT END MOVE SPACES TO R END-READ.
           PERFORM UNTIL R-A2 NOT = WS-SET
               DISPLAY " " R-KEY WITH NO ADVANCING
               READ F NEXT RECORD AT END MOVE SPACES TO R END-READ
           END-PERFORM.
           DISPLAY " ".
       END PROGRAM PB2693DOC.
      *>--- test
      *> id: pb5117_random_read_dup_status
      *> rules: [GR-14.9.30.4-27]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5117 - a RANDOM READ of an alternate key that has duplicates, from COBOL-2002: I-O status 00.
      *>
      *> §2023:14.9.30.4 GR27 (checked with scripts/spec/cite.py --check): I-O status '02' is set when the READ is
      *> successful, "an indexed file is being sequentially accessed", the key of reference is an alternate key and the
      *> next record has the same key; a READ with a KEY phrase is a random access, so it sets '00'.  (COBOL-85's rule
      *> names no access mode and answers 02: see pb5117_random_read_dup_status_1985.)
      *>
      *> Records 0001AA 0002AA 0003AA 0004BB.  READ KEY AA: 00.  READ NEXT 0002AA: next 0003AA equals it: 02.
      *> READ NEXT 0003AA: next 0004BB differs: 00.  READ KEY BB: 00.  READ KEY IS R-KEY: 00.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5117B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5117b.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-AK WITH DUPLICATES
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(4).
          05 R-AK  PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "0001AA" TO R.
           WRITE R.
           MOVE "0002AA" TO R.
           WRITE R.
           MOVE "0003AA" TO R.
           WRITE R.
           MOVE "0004BB" TO R.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
           MOVE "AA" TO R-AK.
           READ F KEY IS R-AK INVALID KEY DISPLAY "RA-INV".
           DISPLAY "READ ALT AA " R " " F-ST.
           READ F NEXT AT END DISPLAY "N1-END".
           DISPLAY "READ NEXT " R " " F-ST.
           READ F NEXT AT END DISPLAY "N2-END".
           DISPLAY "READ NEXT " R " " F-ST.
           MOVE "BB" TO R-AK.
           READ F KEY IS R-AK INVALID KEY DISPLAY "RB-INV".
           DISPLAY "READ ALT BB " R " " F-ST.
           MOVE "0001" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "RP-INV".
           DISPLAY "READ PRIME 0001 " R " " F-ST.
           CLOSE F.
           GOBACK.
       END PROGRAM PB5117B.
      *>--- test
      *> id: pb5117_random_read_dup_status_1985
      *> rules: [GR-14.9.30.4-27]
      *> accept: [85]
      *>---
      *> kb/Work PB5117 - a RANDOM READ of an alternate key that has duplicates, at COBOL-85: I-O status 02.
      *>
      *> §1985:IX.1.3.4 GRL2.1 (checked with scripts/spec/cite.py --check): "For a READ statement, the key value
      *> for the current key of reference is equal to the value of the same key in the next record within the current
      *> key of reference." The rule names no access mode, so a READ with a KEY phrase is covered; the record made
      *> available is the first of the duplicates released.  From COBOL-2002 the rule is limited
      *> to a READ with NEXT or PREVIOUS (§2023:14.9.30.4 GR27): see pb5117_random_read_dup_status.
      *>
      *> Records 0001AA 0002AA 0003AA 0004BB.  READ KEY AA makes 0001AA available and 0002AA has the same key: 02.
      *> READ NEXT 0002AA: next 0003AA equals it: 02.  READ NEXT 0003AA: next 0004BB differs: 00.  READ KEY BB: only
      *> one record: 00.  READ KEY IS R-KEY (the prime key never repeats): 00.
      *> Each WRITE carries INVALID KEY: with no USE procedure the 1985 text requires it (§1985:IX.4.9.3 SR3); the
      *> duplicate alternate key is a successful WRITE, so no phrase runs.
      *>
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5117A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5117a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-AK WITH DUPLICATES
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(4).
          05 R-AK  PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "0001AA" TO R.
           WRITE R INVALID KEY DISPLAY "W1-INV".
           MOVE "0002AA" TO R.
           WRITE R INVALID KEY DISPLAY "W2-INV".
           MOVE "0003AA" TO R.
           WRITE R INVALID KEY DISPLAY "W3-INV".
           MOVE "0004BB" TO R.
           WRITE R INVALID KEY DISPLAY "W4-INV".
           CLOSE F.
           OPEN INPUT F.
           MOVE "AA" TO R-AK.
           READ F KEY IS R-AK INVALID KEY DISPLAY "RA-INV".
           DISPLAY "READ ALT AA " R " " F-ST.
           READ F NEXT AT END DISPLAY "N1-END".
           DISPLAY "READ NEXT " R " " F-ST.
           READ F NEXT AT END DISPLAY "N2-END".
           DISPLAY "READ NEXT " R " " F-ST.
           MOVE "BB" TO R-AK.
           READ F KEY IS R-AK INVALID KEY DISPLAY "RB-INV".
           DISPLAY "READ ALT BB " R " " F-ST.
           MOVE "0001" TO R-KEY.
           READ F KEY IS R-KEY INVALID KEY DISPLAY "RP-INV".
           DISPLAY "READ PRIME 0001 " R " " F-ST.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM PB5117A.
