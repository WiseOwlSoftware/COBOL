      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_table20_seq_relative
      *> rules: [GR-9.1.13.2-1, GR-9.1.13.7-7, GR-9.1.13.7-8, GR-9.1.13.7-9, GR-14.9.27.4-8, GR-14.9.35.4-1, GR-14.9.35.4-3, GR-14.9.41.4-1]
      *> accept: [2002, 2023]
      *> portable: unverified
      *> constructs: [start-first-last-2002]
      *>---
      *> ISO §2023:14.9.27.4 GR8 — "In Table 20, Permissible I-O statements
      *> by access mode and open mode, 'X' at an intersection indicates
      *> that the specified statement, used in the access mode given
      *> for that row, may be used with the open mode given at the top
      *> of the column."
      *> This program walks Table 20 for the SEQUENTIAL and RELATIVE
      *> organizations; l1_table20_indexed.cob walks it for INDEXED.
      *> Every X cell is exercised and shall report success; every
      *> BLANK cell is exercised and shall report the status
      *> §2023:9.1.13.7 names for it:
      *>   item 7 → '47'  READ or START, connector not open input/I-O
      *>   item 8 → '48'  WRITE: a) access sequential and not open
      *>                  extend/output; b) access random or dynamic
      *>                  and not open I-O/output
      *>   item 9 → '49'  REWRITE or DELETE RECORD, not open I-O
      *> The Extend column for the Random and Dynamic rows is blank but
      *> UNREACHABLE from legal source — §2023:14.9.27.3 SR2 confines EXTEND
      *> to sequential access — so it is pinned at the runtime instead,
      *> by unit:Table20WriteOpenModeTests (kb/Work PB325).
      *> Table 20's rows are keyed on the ACCESS MODE, not on the
      *> organization, so the Sequential row's START cells govern a
      *> sequential-ORGANIZATION file too — the FIRST/LAST form
      *> §2023:14.9.41.3 SR2 requires there. They are walked on QS below
      *> (kb/Work PB352; until it landed the statement never reached a
      *> bound node on this organization and the cells were unwalkable).
      *> The Random row's START is blank in every column: §2023:14.9.41.3
      *> SR1 rejects it at compile time (see
      *> conformance:cases/14.9.27-OPEN/pb325-start-random-access).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TB20A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT QS ASSIGN TO "l1tb20a-q.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT RS ASSIGN TO "l1tb20a-rs.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RKS
               FILE STATUS IS ST-S.
           SELECT RR ASSIGN TO "l1tb20a-rr.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RKR
               FILE STATUS IS ST-R.
           SELECT RV ASSIGN TO "l1tb20a-rd.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKD
               FILE STATUS IS ST-D.
       DATA DIVISION.
       FILE SECTION.
       FD QS.
       01 Q-REC PIC X(6).
       FD RS.
       01 S-REC PIC X(6).
       FD RR.
       01 R-REC PIC X(6).
       FD RV.
       01 D-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 RKS  PIC 9(4).
       01 RKR  PIC 9(4).
       01 RKD  PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-D PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ================= SEQUENTIAL organization (access sequential)
           OPEN OUTPUT QS
           DISPLAY "QS-O-OPEN=" ST-Q
           MOVE "Q00001" TO Q-REC
           WRITE Q-REC
           DISPLAY "QS-O-W=" ST-Q
           MOVE "Q00002" TO Q-REC
           WRITE Q-REC
           DISPLAY "QS-O-W2=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-O-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-O-RW=" ST-Q
           START QS FIRST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-O-ST=" ST-Q
           CLOSE QS
           OPEN INPUT QS
           DISPLAY "QS-I-OPEN=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-I-R=" ST-Q
           WRITE Q-REC
           DISPLAY "QS-I-W=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-I-RW=" ST-Q
           START QS FIRST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-I-ST=" ST-Q
           CLOSE QS
           OPEN I-O QS
           DISPLAY "QS-IO-OPEN=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-IO-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-IO-RW=" ST-Q
           WRITE Q-REC
           DISPLAY "QS-IO-W=" ST-Q
           START QS LAST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-IO-ST=" ST-Q
           CLOSE QS
           OPEN EXTEND QS
           DISPLAY "QS-E-OPEN=" ST-Q
           MOVE "Q00003" TO Q-REC
           WRITE Q-REC
           DISPLAY "QS-E-W=" ST-Q
           READ QS AT END CONTINUE END-READ
           DISPLAY "QS-E-R=" ST-Q
           REWRITE Q-REC
           DISPLAY "QS-E-RW=" ST-Q
           START QS LAST
               INVALID KEY CONTINUE
               NOT INVALID KEY CONTINUE
           END-START
           DISPLAY "QS-E-ST=" ST-Q
           CLOSE QS
      *> ================= RELATIVE organization, ACCESS SEQUENTIAL
           OPEN OUTPUT RS
           DISPLAY "RS-O-OPEN=" ST-S
           MOVE "R00001" TO S-REC
           WRITE S-REC
           DISPLAY "RS-O-W=" ST-S
           MOVE "R00002" TO S-REC
           WRITE S-REC
           DISPLAY "RS-O-W2=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-O-R=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-O-ST=" ST-S
           REWRITE S-REC
           DISPLAY "RS-O-RW=" ST-S
           DELETE RS RECORD
           DISPLAY "RS-O-D=" ST-S
           CLOSE RS
           OPEN INPUT RS
           DISPLAY "RS-I-OPEN=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-I-R=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-I-ST=" ST-S
           WRITE S-REC
           DISPLAY "RS-I-W=" ST-S
           REWRITE S-REC
           DISPLAY "RS-I-RW=" ST-S
           DELETE RS RECORD
           DISPLAY "RS-I-D=" ST-S
           CLOSE RS
           OPEN I-O RS
           DISPLAY "RS-IO-OPEN=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-IO-R=" ST-S
           REWRITE S-REC
           DISPLAY "RS-IO-RW=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-IO-R2=" ST-S
           DELETE RS RECORD
           DISPLAY "RS-IO-D=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-IO-ST=" ST-S
           WRITE S-REC
           DISPLAY "RS-IO-W=" ST-S
           CLOSE RS
           OPEN EXTEND RS
           DISPLAY "RS-E-OPEN=" ST-S
           MOVE "R00003" TO S-REC
           WRITE S-REC
           DISPLAY "RS-E-W=" ST-S
           READ RS AT END CONTINUE END-READ
           DISPLAY "RS-E-R=" ST-S
           MOVE 1 TO RKS
           START RS KEY IS EQUAL TO RKS
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RS-E-ST=" ST-S
           REWRITE S-REC
           DISPLAY "RS-E-RW=" ST-S
           DELETE RS RECORD
           DISPLAY "RS-E-D=" ST-S
           CLOSE RS
      *> ================= RELATIVE organization, ACCESS RANDOM
           OPEN OUTPUT RR
           DISPLAY "RR-O-OPEN=" ST-R
           MOVE 1 TO RKR
           MOVE "R00001" TO R-REC
           WRITE R-REC
           DISPLAY "RR-O-W=" ST-R
           MOVE 2 TO RKR
           MOVE "R00002" TO R-REC
           WRITE R-REC
           DISPLAY "RR-O-W2=" ST-R
           MOVE 1 TO RKR
           READ RR
           DISPLAY "RR-O-R=" ST-R
           REWRITE R-REC
           DISPLAY "RR-O-RW=" ST-R
           DELETE RR RECORD
           DISPLAY "RR-O-D=" ST-R
           CLOSE RR
           OPEN INPUT RR
           DISPLAY "RR-I-OPEN=" ST-R
           MOVE 1 TO RKR
           READ RR
           DISPLAY "RR-I-R=" ST-R
           WRITE R-REC
           DISPLAY "RR-I-W=" ST-R
           REWRITE R-REC
           DISPLAY "RR-I-RW=" ST-R
           DELETE RR RECORD
           DISPLAY "RR-I-D=" ST-R
           CLOSE RR
           OPEN I-O RR
           DISPLAY "RR-IO-OPEN=" ST-R
           MOVE 1 TO RKR
           READ RR
           DISPLAY "RR-IO-R=" ST-R
           REWRITE R-REC
           DISPLAY "RR-IO-RW=" ST-R
           MOVE 3 TO RKR
           MOVE "R00003" TO R-REC
           WRITE R-REC
           DISPLAY "RR-IO-W=" ST-R
           MOVE 2 TO RKR
           DELETE RR RECORD
           DISPLAY "RR-IO-D=" ST-R
           CLOSE RR
      *> ================= RELATIVE organization, ACCESS DYNAMIC
           OPEN OUTPUT RV
           DISPLAY "RV-O-OPEN=" ST-D
           MOVE 1 TO RKD
           MOVE "R00001" TO D-REC
           WRITE D-REC
           DISPLAY "RV-O-W=" ST-D
           MOVE 2 TO RKD
           MOVE "R00002" TO D-REC
           WRITE D-REC
           DISPLAY "RV-O-W2=" ST-D
           MOVE 1 TO RKD
           READ RV
           DISPLAY "RV-O-R=" ST-D
           START RV KEY IS EQUAL TO RKD
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RV-O-ST=" ST-D
           REWRITE D-REC
           DISPLAY "RV-O-RW=" ST-D
           DELETE RV RECORD
           DISPLAY "RV-O-D=" ST-D
           CLOSE RV
           OPEN INPUT RV
           DISPLAY "RV-I-OPEN=" ST-D
           MOVE 1 TO RKD
           READ RV
           DISPLAY "RV-I-R=" ST-D
           START RV KEY IS EQUAL TO RKD
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RV-I-ST=" ST-D
           WRITE D-REC
           DISPLAY "RV-I-W=" ST-D
           REWRITE D-REC
           DISPLAY "RV-I-RW=" ST-D
           DELETE RV RECORD
           DISPLAY "RV-I-D=" ST-D
           CLOSE RV
           OPEN I-O RV
           DISPLAY "RV-IO-OPEN=" ST-D
           MOVE 1 TO RKD
           READ RV
           DISPLAY "RV-IO-R=" ST-D
           REWRITE D-REC
           DISPLAY "RV-IO-RW=" ST-D
           MOVE 3 TO RKD
           MOVE "R00003" TO D-REC
           WRITE D-REC
           DISPLAY "RV-IO-W=" ST-D
           MOVE 1 TO RKD
           START RV KEY IS EQUAL TO RKD
               INVALID KEY CONTINUE
           END-START
           DISPLAY "RV-IO-ST=" ST-D
           MOVE 2 TO RKD
           DELETE RV RECORD
           DISPLAY "RV-IO-D=" ST-D
           CLOSE RV
           GOBACK.
       END PROGRAM L1TB20A.
      *>--- test
      *> id: l1_rewrite_alt_key_order
      *> rules: [GR-9.1.13.2-2, GR-14.9.30.4-26, GR-14.9.30.4-32, GR-14.9.35.4-24]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO 14.9.35.4 GR24 - a REWRITE repositions the record in the
      *> duplicate sets of the alternate keys it CHANGED, and in no
      *> others.  Each alternate key's retrieval order is its own.
      *> GR24 a) "When the value of a specific alternate record key is
      *>   not changed, the order of retrieval when that key is the key
      *>   of reference remains unchanged."
      *> GR24 b) "When the value of a specific alternate record key is
      *>   changed, ... the record is logically positioned last within
      *>   the set of duplicate records where the alternate record key
      *>   value is equal to the same alternate key value in one or
      *>   more records in the file".
      *> 14.9.30.4 GR26 fixes what "order" means: duplicates under the
      *> key of reference come back in RELEASE order; GR32 makes the
      *> random read return "the first record in a sequence of
      *> duplicates that was released to the operating environment".
      *> 9.1.13.2 2 c) sets '02' only when "the record just written
      *> CREATED a duplicate key value" - an unchanged key that already
      *> duplicated created nothing.
      *> Statuses on the sequential walks are 14.9.30.4 GR27 a): '02'
      *> when the record that FOLLOWS duplicates the alternate key of
      *> reference.  A format-2 random READ is not a sequential access,
      *> so GR27 never applies to it - it reports '00'.
      *>
      *> Released: 01/AA/PP, 02/AA/PP, 03/BB/PP.
      *>   R-A1: AA(01,02) BB(03)      R-A2: PP(01,02,03)
      *> LEG A - the baseline walks and the random read.
      *> LEG B - REWRITE 01 changing R-A1 only (AA -> CC).  GR24 b)
      *>   moves it under R-A1: AA(02) BB(03) CC(01) -> 02,03,01.
      *>   GR24 a) leaves R-A2 alone: still 01,02,03 - one release
      *>   ordinal per RECORD reordered it to 02,03,01 as well.  The
      *>   REWRITE creates no duplicate (CC is unique; PP is unchanged
      *>   and duplicated before the statement ran), so 9.1.13.2 2 c)
      *>   gives '00'.
      *> LEG C - REWRITE 03 changing R-A1 BB -> AA.  That DOES create a
      *>   duplicate ('02') and GR24 b) puts 03 LAST in the AA set:
      *>   AA(02,03) CC(01) -> 02,03,01.  R-A2 still 01,02,03.
      *> LEG D - CLOSE and re-OPEN: both orders survive in the physical
      *>   file, which is written in an order that is simultaneously
      *>   every key's release order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RWA01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rwa01.dat"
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
       01 WS-TAG PIC X.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F.
           MOVE "01" TO R-KEY.
           MOVE "AA" TO R-A1.
           MOVE "PP" TO R-A2.
           WRITE R.
           MOVE "02" TO R-KEY.
           MOVE "AA" TO R-A1.
           MOVE "PP" TO R-A2.
           WRITE R.
           MOVE "03" TO R-KEY.
           MOVE "BB" TO R-A1.
           MOVE "PP" TO R-A2.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
      *> LEG A - baseline.
           MOVE "A" TO WS-TAG.
           PERFORM WALK-A2.
           PERFORM WALK-A1.
           PERFORM RANDOM-A2.
      *> LEG B - change R-A1 of record 01 only.
           MOVE "01" TO R-KEY.
           READ F KEY IS R-KEY
               INVALID KEY DISPLAY "B-READ-INV"
           END-READ.
           MOVE "CC" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "B-RW-INV" END-REWRITE.
           DISPLAY "BW=" F-ST.
           MOVE "B" TO WS-TAG.
           PERFORM WALK-A2.
           PERFORM WALK-A1.
           PERFORM RANDOM-A2.
      *> LEG C - change R-A1 of record 03 into the AA duplicate set.
           MOVE "03" TO R-KEY.
           READ F KEY IS R-KEY
               INVALID KEY DISPLAY "C-READ-INV"
           END-READ.
           MOVE "AA" TO R-A1.
           REWRITE R INVALID KEY DISPLAY "C-RW-INV" END-REWRITE.
           DISPLAY "CW=" F-ST.
           MOVE "C" TO WS-TAG.
           PERFORM WALK-A2.
           PERFORM WALK-A1.
           CLOSE F.
      *> LEG D - both orders survive the physical file.
           OPEN INPUT F.
           MOVE "D" TO WS-TAG.
           PERFORM WALK-A2.
           PERFORM WALK-A1.
           CLOSE F.
           GOBACK.
       WALK-A2.
           MOVE "PP" TO R-A2.
           START F KEY IS NOT LESS R-A2
               INVALID KEY DISPLAY "W2-START-INV"
           END-START.
           READ F NEXT AT END DISPLAY "W2-ATEND-1" END-READ.
           DISPLAY WS-TAG "2a=" R-KEY " " F-ST.
           READ F NEXT AT END DISPLAY "W2-ATEND-2" END-READ.
           DISPLAY WS-TAG "2b=" R-KEY " " F-ST.
           READ F NEXT AT END DISPLAY "W2-ATEND-3" END-READ.
           DISPLAY WS-TAG "2c=" R-KEY " " F-ST.
       WALK-A1.
           MOVE "AA" TO R-A1.
           START F KEY IS NOT LESS R-A1
               INVALID KEY DISPLAY "W1-START-INV"
           END-START.
           READ F NEXT AT END DISPLAY "W1-ATEND-1" END-READ.
           DISPLAY WS-TAG "1a=" R-KEY " " F-ST.
           READ F NEXT AT END DISPLAY "W1-ATEND-2" END-READ.
           DISPLAY WS-TAG "1b=" R-KEY " " F-ST.
           READ F NEXT AT END DISPLAY "W1-ATEND-3" END-READ.
           DISPLAY WS-TAG "1c=" R-KEY " " F-ST.
       RANDOM-A2.
           MOVE "PP" TO R-A2.
           READ F KEY IS R-A2
               INVALID KEY DISPLAY "R2-INV"
           END-READ.
           DISPLAY WS-TAG "R=" R-KEY " " F-ST.
       END PROGRAM L1RWA01.
      *>--- test
      *> id: l1_read_alt_dup_walk
      *> rules: [GR-9.1.13.2-2, GR-9.1.13.4-1, GR-14.9.30.4-21, GR-14.9.30.4-26, GR-14.9.30.4-27]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.30.4 GR21 indexed rule f + GR27 — the sequential walk
      *> when the previous operation was a successful READ and the key
      *> of reference IS an alternate key that allows duplicates.
      *> f.1 "If NEXT is specified or implied, and there exists in the
      *>      physical file a record whose key value is equal to the
      *>      key of reference and whose logical position within the
      *>      set of duplicates is after the record that was made
      *>      available by that prior READ statement, the record within
      *>      the set of duplicates that is immediately after the
      *>      record that was made available by that prior READ
      *>      statement.  Otherwise, the first record in the physical
      *>      file whose key value is greater than the key of reference
      *>      value."
      *> f.2 is the mirror for PREVIOUS: the duplicate immediately
      *>      before, otherwise the LAST record of the greatest smaller
      *>      key.  (f.2's printed text is garbled — "is made
      *>      available." lands mid-sentence — but it mirrors f.1.)
      *> "Logical position within the set of duplicates" is fixed by
      *> GR26: duplicates are made available "in the same order, or, in
      *> the case of PREVIOUS, in the reverse order, in which they are
      *> released by execution of WRITE statements" — RELEASE order,
      *> NOT prime-key order.  The records below are therefore released
      *> OUT of prime order (03, 01, 04, 02) so the two orders differ:
      *> release order among the XX duplicates is 03, 01, 02.
      *> GR27 sets the I-O status to '02' on a successful sequential
      *> read whose key of reference is an alternate record key when
      *> a) the FOLLOWING record duplicates that key (NEXT), or
      *> b) the record immediately PRECEDING it does (PREVIOUS).
      *>
      *> Alternate-key sequence (alt value, release order):
      *>     XX/03  XX/01  XX/02  YY/04
      *> LEG A (NEXT):     03, 01, 02, 04 then at end — a prime-order
      *>   walk would give 01, 02, 03, 04 and a "next greater prime"
      *>   walk would leave 02 behind 04.  Statuses 02,02,00,00 are
      *>   GR27 a): only the last XX has no duplicate after it.
      *> LEG B (PREVIOUS): 04, 02, 01, 03 then at end — the exact
      *>   reverse (GR26).  B2 is f.2's "otherwise" arm: the LAST
      *>   record of the XX duplicate set, not its first.  Statuses
      *>   00,02,02,00 are GR27 b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1RDF01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1rdf01.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT WITH DUPLICATES
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 R-KEY PIC X(2).
          05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01 F-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Released out of prime order so GR26 release order (03,01,02)
      *> and prime order (01,02,03) disagree on the XX duplicate set.
           OPEN OUTPUT F.
           MOVE "03" TO R-KEY.
           MOVE "XX" TO R-ALT.
           WRITE R.
           MOVE "01" TO R-KEY.
           MOVE "XX" TO R-ALT.
           WRITE R.
           MOVE "04" TO R-KEY.
           MOVE "YY" TO R-ALT.
           WRITE R.
           MOVE "02" TO R-KEY.
           MOVE "XX" TO R-ALT.
           WRITE R.
           CLOSE F.
           OPEN INPUT F.
      *> LEG A - forward over the alternate key of reference.
           MOVE "AA" TO R-ALT.
           START F KEY IS >= R-ALT
               INVALID KEY DISPLAY "A-START-INV"
           END-START.
           DISPLAY "A0=" F-ST.
           READ F NEXT AT END DISPLAY "A1-ATEND" END-READ.
           DISPLAY "A1=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A2-ATEND" END-READ.
           DISPLAY "A2=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A3-ATEND" END-READ.
           DISPLAY "A3=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A4-ATEND" END-READ.
           DISPLAY "A4=" F-ST " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A5-ATEND=" F-ST END-READ.
      *> LEG B - reverse over the same key of reference.  The START
      *> re-establishes a valid file position indicator after the at
      *> end above (§2023:14.9.41.4 GR16/GR17).
           MOVE "ZZ" TO R-ALT.
           START F KEY IS <= R-ALT
               INVALID KEY DISPLAY "B-START-INV"
           END-START.
           DISPLAY "B0=" F-ST.
           READ F PREVIOUS AT END DISPLAY "B1-ATEND" END-READ.
           DISPLAY "B1=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "B2-ATEND" END-READ.
           DISPLAY "B2=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "B3-ATEND" END-READ.
           DISPLAY "B3=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "B4-ATEND" END-READ.
           DISPLAY "B4=" F-ST " " R-KEY "/" R-ALT.
           READ F PREVIOUS AT END DISPLAY "B5-ATEND=" F-ST END-READ.
           CLOSE F.
           GOBACK.
       END PROGRAM L1RDF01.
      *>--- test
      *> id: pb5480_indexed_read_record_length_conflict
      *> rules: [GR-9.1.13.2-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5480, PB6161. Status 04: "A READ statement is
      *> successfully executed but the physical record from the file is
      *> shorter than or longer than the minimum or maximum length of
      *> records allowed for the fixed file attributes for that file"
      *> (§2023:9.1.13.2 GR3); 2002: "the READ statement is successful
      *> and an I-O status is set indicating a record length conflict
      *> has occurred" (§2002:14.8.29.3 GR13). The reader's minimum and
      *> maximum record size is its RECORD clause, 5 TO 10
      *> (docs/conformance D-IO-STATUS-04). The reader opens INPUT on a
      *> zero-byte file, which holds no attribute to validate, and a
      *> second connector opens the same file I-O and writes records
      *> outside that size. Every SELECT is SHARING WITH ALL OTHER, so
      *> the sharing facility admits the second OPEN (§2023:9.1.15); at
      *> COBOL-85 the same OPEN is an OPEN of a file in the open mode,
      *> 41 (kb/Work PB6161), so this route exists from 2002 only.
      *> A 4-, a 20- and a 7-character record: the first two are
      *> outside 5 TO 10 (the long one truncated on the right to 10),
      *> status 04 each, by random READ and by READ NEXT; the third is
      *> inside, 00. The record area right of a short record is
      *> undefined, so only the characters read are displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5480I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "PB5480I.DAT" FILE STATUS IS FSS
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
           SELECT WF ASSIGN TO "PB5480I.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS WK FILE STATUS IS FSW
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
           SELECT RDF ASSIGN TO "PB5480I.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS RK FILE STATUS IS FSR
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ.
       01  SQR PIC X(4).
       FD  WF RECORD VARYING FROM 4 TO 20 DEPENDING ON LW.
       01  WR.
           02 WK PIC X(4).
           02 WD PIC X(16).
       FD  RDF RECORD VARYING FROM 5 TO 10 DEPENDING ON LR.
       01  RR.
           02 RK PIC X(4).
           02 RDT PIC X(6).
       WORKING-STORAGE SECTION.
       01  FSS PIC XX.
       01  FSW PIC XX.
       01  FSR PIC XX.
       01  LW PIC 99.
       01  LR PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION. USE AFTER STANDARD EXCEPTION PROCEDURE ON WF RDF.
       D1. CONTINUE.
       END DECLARATIVES.
       M SECTION.
       P.
           OPEN OUTPUT SQ. CLOSE SQ.
           OPEN INPUT RDF. DISPLAY "R OPEN " FSR.
           OPEN I-O WF.
           MOVE ALL "A" TO WR. MOVE "K001" TO WK. MOVE 4 TO LW.
           WRITE WR.
           MOVE ALL "B" TO WR. MOVE "K002" TO WK. MOVE 20 TO LW.
           WRITE WR.
           MOVE ALL "C" TO WR. MOVE "K003" TO WK. MOVE 7 TO LW.
           WRITE WR.
           CLOSE WF.
           MOVE "K001" TO RK.
           READ RDF.
           DISPLAY "RANDOM 1 " FSR " [" RR(1:4) "]".
           MOVE "K002" TO RK.
           READ RDF.
           DISPLAY "RANDOM 2 " FSR " [" RR "]".
           MOVE "K003" TO RK.
           READ RDF.
           DISPLAY "RANDOM 3 " FSR " [" RR(1:7) "]".
           MOVE "K001" TO RK.
           START RDF KEY IS EQUAL TO RK.
           READ RDF NEXT.
           DISPLAY "NEXT 1 " FSR " [" RR(1:4) "]".
           READ RDF NEXT.
           DISPLAY "NEXT 2 " FSR " [" RR "]".
           READ RDF NEXT.
           DISPLAY "NEXT 3 " FSR " [" RR(1:7) "]".
           CLOSE RDF.
           GOBACK.
       END PROGRAM PB5480I.
      *>--- test
      *> id: pb5480_relative_read_record_length_conflict
      *> rules: [GR-9.1.13.2-3]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5480, PB6161. Status 04: "A READ statement is
      *> successfully executed but the physical record from the file is
      *> shorter than or longer than the minimum or maximum length of
      *> records allowed for the fixed file attributes for that file"
      *> (§2023:9.1.13.2 GR3); 2002: "the READ statement is successful
      *> and an I-O status is set indicating a record length conflict
      *> has occurred" (§2002:14.8.29.3 GR13). The reader's minimum and
      *> maximum record size is its RECORD clause, 5 TO 10
      *> (docs/conformance D-IO-STATUS-04). The reader opens INPUT on a
      *> zero-byte file, which holds no attribute to validate, and a
      *> second connector opens the same file I-O and writes records
      *> outside that size. Every SELECT is SHARING WITH ALL OTHER, so
      *> the sharing facility admits the second OPEN (§2023:9.1.15); at
      *> COBOL-85 the same OPEN is an OPEN of a file in the open mode,
      *> 41 (kb/Work PB6161), so this route exists from 2002 only.
      *> A 3-, a 20- and a 7-character record: the first two are
      *> outside 5 TO 10 (the long one truncated on the right to 10),
      *> status 04 each, by random READ and by READ NEXT; the third is
      *> inside, 00. The record area right of a short record is
      *> undefined, so only the characters read are displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5480R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "PB5480R.REL" FILE STATUS IS FSS
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
           SELECT WF ASSIGN TO "PB5480R.REL"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS FSW
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
           SELECT RDF ASSIGN TO "PB5480R.REL"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK2 FILE STATUS IS FSR
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ.
       01  SQR PIC X(4).
       FD  WF RECORD VARYING FROM 1 TO 20 DEPENDING ON LW.
       01  WR PIC X(20).
       FD  RDF RECORD VARYING FROM 5 TO 10 DEPENDING ON LR.
       01  RR PIC X(10).
       WORKING-STORAGE SECTION.
       01  FSS PIC XX.
       01  FSW PIC XX.
       01  FSR PIC XX.
       01  RK PIC 9(4) VALUE 1.
       01  RK2 PIC 9(4) VALUE 1.
       01  LW PIC 99 VALUE 3.
       01  LR PIC 99.
       PROCEDURE DIVISION.
       P.
           OPEN OUTPUT SQ. CLOSE SQ.
           OPEN INPUT RDF. DISPLAY "R OPEN " FSR.
           OPEN I-O WF.
           MOVE ALL "A" TO WR. MOVE 3 TO LW. MOVE 1 TO RK.
           WRITE WR INVALID KEY DISPLAY "IKW1".
           MOVE ALL "B" TO WR. MOVE 20 TO LW. MOVE 2 TO RK.
           WRITE WR INVALID KEY DISPLAY "IKW2".
           MOVE ALL "C" TO WR. MOVE 7 TO LW. MOVE 3 TO RK.
           WRITE WR INVALID KEY DISPLAY "IKW3".
           CLOSE WF.
           MOVE 1 TO RK2.
           READ RDF INVALID KEY DISPLAY "IKR".
           DISPLAY "RANDOM 1 " FSR " [" RR(1:3) "]".
           MOVE 2 TO RK2.
           READ RDF INVALID KEY DISPLAY "IKR".
           DISPLAY "RANDOM 2 " FSR " [" RR "]".
           MOVE 3 TO RK2.
           READ RDF INVALID KEY DISPLAY "IKR".
           DISPLAY "RANDOM 3 " FSR " [" RR(1:7) "]".
           MOVE 1 TO RK2.
           START RDF KEY IS EQUAL TO RK2 INVALID KEY DISPLAY "IKS".
           READ RDF NEXT AT END DISPLAY "END".
           DISPLAY "NEXT 1 " FSR " [" RR(1:3) "]".
           READ RDF NEXT AT END DISPLAY "END".
           DISPLAY "NEXT 2 " FSR " [" RR "]".
           READ RDF NEXT AT END DISPLAY "END".
           DISPLAY "NEXT 3 " FSR " [" RR(1:7) "]".
           CLOSE RDF.
           GOBACK.
       END PROGRAM PB5480R.
      *>--- test
      *> id: l1_open_optional_input_absent
      *> rules: [GR-9.1.13.2-4, GR-14.9.27.4-13]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.27.4 GR13 — "If the file is not present, and the
      *> INPUT phrase is specified in the OPEN statement, and the
      *> OPTIONAL clause is specified in the file control entry for
      *> file-name-1, the file position indicator in the file connector
      *> referenced by file-name-1 is set to indicate that an optional
      *> input file is not present."
      *> The rule sets a STATE, so it is observed through the three
      *> statements the standard defines over that state, on all three
      *> organizations (the rule names none, so it holds for each):
      *>   OPEN itself — §2023:9.1.13.2 GR4a: "For an OPEN statement, it
      *>     is successfully executed but the file is described as
      *>     optional and the physical file is not present" ⇒ '05'.
      *>   a sequential READ — §2023:14.9.30.4 GR21: "If the file position
      *>     indicator indicates that an optional input file is not
      *>     present … the I-O status value … is set to '10', the at
      *>     end condition exists"; also §2023:9.1.13.4 item 1c.
      *>   a START — §2023:14.9.41.4 GR5: "If, at the time of the execution
      *>     of the START statement, the file position indicator
      *>     indicates that an optional input file is not present, the
      *>     invalid key condition exists and the execution of the
      *>     START statement is unsuccessful", and §2023:9.1.13.5 GR3b
      *>     names the value: "a START or random READ statement is
      *>     attempted on a file described as optional and the physical
      *>     file is not present" ⇒ '23'.
      *> GR13 vs GR17: the INPUT phrase does NOT create the file — GR17
      *> gives creation to EXTEND and I-O only. Q-AGAIN re-opens the
      *> same file-name and gets '05' a second time; had the first OPEN
      *> created it, §2023:9.1.13.2 GR4a could not apply and the value
      *> would be '00'.
      *> Each observation starts from a fresh OPEN, because §2023:14.9.41.4
      *> GR7 and §2023:14.9.30.4 GR24b overwrite the file position indicator
      *> once a START or READ has failed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL FQ ASSIGN TO "l1opn13q.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT OPTIONAL FR ASSIGN TO "l1opn13r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT OPTIONAL FX ASSIGN TO "l1opn13x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD FQ.
       01 Q-REC PIC X(6).
       FD FR.
       01 R-REC PIC X(6).
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(3).
          05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-R PIC XX.
       01 ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- sequential ------------------------------------------
           OPEN INPUT FQ
           DISPLAY "Q-OPEN=" ST-Q
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q-READ=" ST-Q
           CLOSE FQ
           DISPLAY "Q-CLOSE=" ST-Q
           OPEN INPUT FQ
           DISPLAY "Q-AGAIN=" ST-Q
           CLOSE FQ
      *> ---- relative --------------------------------------------
           OPEN INPUT FR
           DISPLAY "R-OPEN=" ST-R
           MOVE 1 TO RK
           START FR KEY IS >= RK
               INVALID KEY DISPLAY "R-INV=YES"
               NOT INVALID KEY DISPLAY "R-INV=NO"
           END-START
           DISPLAY "R-START=" ST-R
           CLOSE FR
           OPEN INPUT FR
           DISPLAY "R-AGAIN=" ST-R
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "R-READ=" ST-R
           CLOSE FR
      *> ---- indexed ---------------------------------------------
           OPEN INPUT FX
           DISPLAY "X-OPEN=" ST-X
           MOVE "K01" TO X-KEY
           START FX KEY IS >= X-KEY
               INVALID KEY DISPLAY "X-INV=YES"
               NOT INVALID KEY DISPLAY "X-INV=NO"
           END-START
           DISPLAY "X-START=" ST-X
           CLOSE FX
           OPEN INPUT FX
           DISPLAY "X-AGAIN=" ST-X
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X-READ=" ST-X
           CLOSE FX
           EXIT PROGRAM.
       END PROGRAM L1OPN13.
      *>--- test
      *> id: l1_open_optional_create
      *> rules: [GR-9.1.13.2-4, GR-9.1.13.4-1, GR-14.9.27.4-17]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.27.4 GR17 — "If the file is not present, and the
      *> EXTEND or I-O phrase is specified in the OPEN statement, and
      *> the OPTIONAL clause is specified in the file control entry for
      *> file-name-1, the OPEN statement creates the file. This
      *> creation takes place as if the following statements were
      *> executed in the order shown: OPEN OUTPUT file-name-1. CLOSE
      *> file-name-1. These statements are followed by execution of the
      *> OPEN statement specified in the source element and the I-O
      *> status value associated with file-name-1 is set to '05'."
      *> (The clause's last three characters are an OCR artifact in the
      *> transcription; §2023:9.1.13.2 GR4a supplies the value outright —
      *> "If the open mode is I-O or extend, the physical file has been
      *> created".)
      *> The rule has SIX arms — three organizations x {EXTEND, I-O} —
      *> and all six are exercised, none inferred from another.
      *> Per arm, all three lines are stated by the rule:
      *>   -OPEN   '05' (§2023:9.1.13.2 GR4a).
      *>   -REOPEN a plain OPEN INPUT of the same file-name now reports
      *>           '00'. §2023:9.1.13.2 GR4a's '05' is defined by "the
      *>           physical file is not present"; a '00' here is only
      *>           possible because the earlier OPEN CREATED the file.
      *>           This is the line that separates GR17 from GR13,
      *>           where the INPUT phrase creates nothing.
      *>   -READ   '10'. The creation is "as if OPEN OUTPUT … CLOSE",
      *>           and §2023:14.9.27.4 GR18 says that leaves a file which
      *>           "contains no records" — so the first sequential READ
      *>           is the at end condition (§2023:9.1.13.4 GR1a).
      *> §2023:14.9.27.3 SR2 confines EXTEND to sequential access mode, so
      *> the keyed connectors below are ACCESS SEQUENTIAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN17.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL QE ASSIGN TO "l1opn17qe.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-QE.
           SELECT OPTIONAL QI ASSIGN TO "l1opn17qi.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-QI.
           SELECT OPTIONAL RE ASSIGN TO "l1opn17re.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-RE.
           SELECT OPTIONAL RI ASSIGN TO "l1opn17ri.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-RI.
           SELECT OPTIONAL XE ASSIGN TO "l1opn17xe.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XE-KEY
               FILE STATUS IS ST-XE.
           SELECT OPTIONAL XI ASSIGN TO "l1opn17xi.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XI-KEY
               FILE STATUS IS ST-XI.
       DATA DIVISION.
       FILE SECTION.
       FD QE.
       01 QE-REC PIC X(6).
       FD QI.
       01 QI-REC PIC X(6).
       FD RE.
       01 RE-REC PIC X(6).
       FD RI.
       01 RI-REC PIC X(6).
       FD XE.
       01 XE-REC.
          05 XE-KEY PIC X(3).
          05 XE-VAL PIC X(3).
       FD XI.
       01 XI-REC.
          05 XI-KEY PIC X(3).
          05 XI-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST-QE PIC XX.
       01 ST-QI PIC XX.
       01 ST-RE PIC XX.
       01 ST-RI PIC XX.
       01 ST-XE PIC XX.
       01 ST-XI PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- sequential organization, EXTEND ---------------------
           OPEN EXTEND QE
           DISPLAY "QE-OPEN=" ST-QE
           CLOSE QE
           OPEN INPUT QE
           DISPLAY "QE-REOPEN=" ST-QE
           READ QE AT END CONTINUE END-READ
           DISPLAY "QE-READ=" ST-QE
           CLOSE QE
      *> ---- sequential organization, I-O ------------------------
           OPEN I-O QI
           DISPLAY "QI-OPEN=" ST-QI
           CLOSE QI
           OPEN INPUT QI
           DISPLAY "QI-REOPEN=" ST-QI
           READ QI AT END CONTINUE END-READ
           DISPLAY "QI-READ=" ST-QI
           CLOSE QI
      *> ---- relative organization, EXTEND -----------------------
           OPEN EXTEND RE
           DISPLAY "RE-OPEN=" ST-RE
           CLOSE RE
           OPEN INPUT RE
           DISPLAY "RE-REOPEN=" ST-RE
           READ RE AT END CONTINUE END-READ
           DISPLAY "RE-READ=" ST-RE
           CLOSE RE
      *> ---- relative organization, I-O --------------------------
           OPEN I-O RI
           DISPLAY "RI-OPEN=" ST-RI
           CLOSE RI
           OPEN INPUT RI
           DISPLAY "RI-REOPEN=" ST-RI
           READ RI AT END CONTINUE END-READ
           DISPLAY "RI-READ=" ST-RI
           CLOSE RI
      *> ---- indexed organization, EXTEND ------------------------
           OPEN EXTEND XE
           DISPLAY "XE-OPEN=" ST-XE
           CLOSE XE
           OPEN INPUT XE
           DISPLAY "XE-REOPEN=" ST-XE
           READ XE AT END CONTINUE END-READ
           DISPLAY "XE-READ=" ST-XE
           CLOSE XE
      *> ---- indexed organization, I-O ---------------------------
           OPEN I-O XI
           DISPLAY "XI-OPEN=" ST-XI
           CLOSE XI
           OPEN INPUT XI
           DISPLAY "XI-REOPEN=" ST-XI
           READ XI AT END CONTINUE END-READ
           DISPLAY "XI-READ=" ST-XI
           CLOSE XI
           EXIT PROGRAM.
       END PROGRAM L1OPN17.
      *>--- test
      *> id: pb317_open_no_rewind_85
      *> rules: [GR-9.1.13.2-6, GR-14.9.27.4-11]
      *> accept: [85, 2002]
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB317N8.
      *> kb/Work PB317, the EDITION-INVARIANCE half. ISO 14.9.27.4 GR11
      *> ("The NO REWIND phrase will be ignored if it does not apply to
      *> the storage medium on which the file resides. If the NO REWIND
      *> phrase is ignored, the OPEN statement is successful and the I-O
      *> status associated with file-name-1 is set to '07'.") carries no
      *> edition gate: the phrase is in the OPEN general format of every
      *> edition this compiler targets, and VERSION_CHANGE_REFERENCE row
      *> 7.12 records that only its SIBLING phrase REVERSED was deleted
      *> in 2002. This program is the 2023 golden's core assertions run
      *> at --std 85, so a future gate on the phrase breaks HERE and not
      *> only in the 2023 corpus. Expected values are computed exactly
      *> as they are for 2023/pb317_open_no_rewind: '07' from GR11 plus
      *> 9.1.13.2 item 6 on the category (a) Non-unit medium, '00' where
      *> no phrase is written (9.1.13.2 item 1), and AAAAAAAA because an
      *> IGNORED phrase leaves 14.9.27.4 GR14's file position indicator
      *> of 1 exactly as a plain OPEN INPUT does. The '07' is WiseOwl's own
      *> answer (every file it provides is on a non-reel/unit medium); the
      *> expected output below shows its class, 0 (kb/Work PB6897).
      *>
      *> kb/Work PB6897: the three NO REWIND statements show only the status class, 0. '07' holds "if it does not
      *> apply to the storage medium" and 00 where it applies, and which medium the ASSIGN literal names is the
      *> implementor's: at 85 §1985:VII.2.3.4 GR3, and on the 2002 leg §2002:12.3.4.2 SR5 ("The meaning and rules for
      *> the allowable specification of device-name-1 and the value of literal-1 are defined by the implementor";
      *> §2002:14.8.26.3 GR9 carries the NO REWIND condition), so no portable program pins 07.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb317n8.dat"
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
           OPEN OUTPUT F
           MOVE "AAAAAAAA" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN INPUT F WITH NO REWIND
           DISPLAY "IN-NOREW=" WS-ST (1:1)
           READ F AT END CONTINUE END-READ
           DISPLAY "READ1=" WS-ST " " F-REC
           CLOSE F
           DISPLAY "CLOSE-PLAIN=" WS-ST
           OPEN OUTPUT F WITH NO REWIND
           DISPLAY "OUT-NOREW=" WS-ST (1:1)
           CLOSE F WITH NO REWIND
           DISPLAY "CLOSE-NOREW=" WS-ST (1:1)
           EXIT PROGRAM.
       END PROGRAM PB317N8.
      *>--- test
      *> id: pb317_open_no_rewind
      *> rules: [GR-9.1.13.2-6, GR-14.9.27.4-11, DOC-A.1-104]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB317NR.
      *> kb/Work PB317. ISO 14.9.27.4 GR11: "The NO REWIND phrase will
      *> be ignored if it does not apply to the storage medium on which
      *> the file resides. If the NO REWIND phrase is ignored, the OPEN
      *> statement is successful and the I-O status associated with
      *> file-name-1 is set to '07'." 9.1.13.2 item 6 fixes which medium
      *> that is: '07' is "An OPEN or CLOSE statement ... successfully
      *> executed but ... an OPEN statement with the NO REWIND phrase
      *> references a physical file on a non-reel/unit medium". Every
      *> file this implementation provides is 14.9.6.4 GR2 category (a)
      *> Non-unit (docs/CONFORMANCE.md section 7, A.1 item 24), so the
      *> phrase is ALWAYS ignored here and 14.9.27.4 GR12 - the rule for
      *> a medium that permits rewinding - never applies.
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THOSE RULES:
      *>   OUT-PLAIN    00  9.1.13.2 item 1 (no phrase written).
      *>   CLOSE-PLAIN  00  same.
      *>   IN-NOREW     07  GR11 + 9.1.13.2 item 6.
      *>   READ1        00  and AAAAAAAA: GR11 IGNORES the phrase, so
      *>                    14.9.27.4 GR14 sets the file position
      *>                    indicator to 1 exactly as for a plain OPEN.
      *>   OUT-NOREW    07  GR11 again - the phrase is ignored on OUTPUT
      *>                    too; SR6 admits INPUT and OUTPUT only.
      *>   READ2-EOF    Y and 10: proof the phrase was IGNORED rather
      *>                    than honoured as GR12 b) would honour it -
      *>                    14.9.27.4 GR18 still created an empty file,
      *>                    so the reopened file is at end (9.1.13.4
      *>                    item 1 a).
      *>   CLOSE-NOREW  07  the CLOSE twin, Table 14 cell c,g - here to
      *>                    prove the two statements now agree.
      *>   OPT-ABSENT   07  an OPTIONAL INPUT file that is not present.
      *>                    9.1.13.2 item 4 a) DESCRIBES '05' for that
      *>                    open; GR11 ASSIGNS '07', and 14.9.27.4
      *>                    assigns '05' only in GR17, whose EXTEND/I-O
      *>                    modes SR6 bars from carrying the phrase. The
      *>                    statement clause's assignment governs
      *>                    (docs/CONFORMANCE.md section 3).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb317nr.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-ST.
           SELECT OPTIONAL G ASSIGN TO "pb317nrg.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-GS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       FD G.
       01 G-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       01 WS-GS PIC XX.
       01 WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F
           DISPLAY "OUT-PLAIN=" WS-ST
           MOVE "AAAAAAAA" TO F-REC
           WRITE F-REC
           MOVE "BBBBBBBB" TO F-REC
           WRITE F-REC
           CLOSE F
           DISPLAY "CLOSE-PLAIN=" WS-ST
           OPEN INPUT F WITH NO REWIND
           DISPLAY "IN-NOREW=" WS-ST
           READ F AT END CONTINUE END-READ
           DISPLAY "READ1=" WS-ST " " F-REC
           CLOSE F
           OPEN OUTPUT F WITH NO REWIND
           DISPLAY "OUT-NOREW=" WS-ST
           CLOSE F
           OPEN INPUT F
           READ F AT END MOVE "Y" TO WS-EOF END-READ
           DISPLAY "READ2-EOF=" WS-EOF " " WS-ST
           CLOSE F WITH NO REWIND
           DISPLAY "CLOSE-NOREW=" WS-ST
           OPEN INPUT G WITH NO REWIND
           DISPLAY "OPT-ABSENT=" WS-GS
           CLOSE G
           GOBACK.
       END PROGRAM PB317NR.
      *>--- test
      *> id: pb1515_io_status_07_open_close_only
      *> rules: [GR-9.1.13.2-6, GR-14.9.27.4-11, GR-14.9.27.4-2, GR-14.9.27.4-25, GR-14.9.6.4-1, GR-14.9.6.4-3, GR-9.1.13.4-1, GR-9.1.13.6-5, GR-9.1.13.7-1, GR-9.1.13.7-2, GR-9.1.13.7-6, GR-14.9.49.4-6, DOC-A.1-103]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1515OC.
      *> kb/Work PB1515. WHICH STATEMENTS MAY SET I-O STATUS '07', AND
      *> WHAT THEY ANSWER WHEN THEY FAIL. ISO 9.1.13.2 item 6: "I-O
      *> status = 07. An OPEN or CLOSE statement is successfully
      *> executed but a CLOSE statement with the NO REWIND, REEL/UNIT,
      *> or FOR REMOVAL phrase or an OPEN statement with the NO REWIND
      *> phrase references a physical file on a non-reel/unit medium."
      *> Annex E.2 item 16: "The setting of I-O Status '07' is now
      *> restricted to the execution of the OPEN and CLOSE statements."
      *> The repository holds no text of an edition before 2023, and
      *> E.2 names neither the other statements nor the condition they
      *> reported, so docs/CONFORMANCE.md section 3 records the
      *> determination that the two statements are the only setters at
      *> EVERY edition (the surveyed implementation, GnuCOBOL 3.2,
      *> sets '07' from CLOSE alone); this test accepts the same
      *> output at 85, 2002, 2014 and 2023 and pins it.
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THE RULES BELOW, NEVER
      *> COPIED FROM A RUN. Each line is one statement and the status
      *> it leaves; USE counts how many times the Format 1 USE
      *> declarative has run (14.9.49.4 GR6: it runs "upon the
      *> unsuccessful execution of an input-output operation unless an
      *> AT END or INVALID KEY phrase takes precedence"; a successful
      *> '07' is no unsuccessful operation, and EC-I-O-WARNING is off
      *> because nothing turns it on, 9.1.13.1). The failures continue
      *> the run unit because the program is equipped to see them: a
      *> FILE STATUS clause and the declarative (DOC-A.1-103).
      *>   ABSENT   35 USE 1  OPEN INPUT WITH NO REWIND of a file that
      *>                      is neither optional nor present: 9.1.13.6
      *>                      item 5. GR11's '07' rides a SUCCESSFUL
      *>                      open only; an unsuccessful OPEN keeps the
      *>                      status that caused it (14.9.27.4 GR25 a).
      *>   OUT      00 USE 1  OPEN OUTPUT creates the file.
      *>   W1,W2    00 USE 1  WRITE sets no '07': it is no OPEN or CLOSE.
      *>   REOPEN   41 USE 2  OPEN OUTPUT WITH NO REWIND of the file
      *>                      connector that is open: 9.1.13.7 item 1.
      *>   W3       00 USE 2  the failed OPEN left F open: "the file is
      *>                      not affected" (14.9.27.4 GR25); the file
      *>                      now holds AAAA, BBBB and CCCC.
      *>   CLOSE-NR 07 USE 2  CLOSE WITH NO REWIND, Table 14 cell c,g.
      *>   CLOSE-NR2 42 USE 3 the same CLOSE on a connector that is not
      *>                      open: 14.9.6.4 GR1 comes before every
      *>                      symbol, so no '07'.
      *>   CLOSE-RL 42 USE 4  CLOSE REEL, the same GR1.
      *>   CLOSE-UR 42 USE 5  CLOSE UNIT FOR REMOVAL, the same GR1.
      *>   IN-NR    07 USE 5  OPEN INPUT WITH NO REWIND, now succeeding.
      *>   R1       00 AAAA   READ sets no '07'; neither the OPEN's
      *>                      '07' nor any later status carries over.
      *>   R2       00 BBBB   READ AT END: the at end condition does
      *>                      not exist, the status is '00'.
      *>   R3       00 CCCC   the third record.
      *>   R4       10 USE 6  READ with no AT END phrase at the end of
      *>                      the file: 9.1.13.4 item 1 a); the USE
      *>                      declarative runs.
      *>   R5       46 USE 7  READ AT END after the at end condition:
      *>                      9.1.13.7 item 6 (the preceding READ
      *>                      caused the at end condition), a logic
      *>                      error and NOT the at end condition, so
      *>                      the AT END imperative does not run and
      *>                      the USE declarative does.
      *>   UNIT-FR  07 USE 7  CLOSE UNIT FOR REMOVAL keeps the file
      *>                      open and its position (14.9.6.4 GR3 e).
      *>   R6       46 USE 8  the unchanged position: still no valid
      *>                      next record.
      *>   CLOSE    00 USE 8  a plain CLOSE is successful: no phrase,
      *>                      no '07' (9.1.13.2 item 1).
      *>   IN2      00        a plain OPEN INPUT.
      *>   S1-S3    00        three READs: AAAA, BBBB, CCCC.
      *>   S4       10 USE 8  READ AT END: the AT END imperative runs
      *>                      and the USE declarative does not (9.1.13.1
      *>                      "no other applicable exception processing
      *>                      statements shall be executed").
      *>   CLOSE2   00 USE 8
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1515oc.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-F.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-F PIC XX.
       01 WS-USE PIC 9 VALUE 0.
       01  WS-USE-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       IO-ERR-P.
           ADD 1 TO WS-USE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT F WITH NO REWIND
           MOVE WS-USE TO WS-USE-E
           DISPLAY "ABSENT=" WS-F " USE=" WS-USE-E
           OPEN OUTPUT F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "OUT=" WS-F " USE=" WS-USE-E
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           MOVE WS-USE TO WS-USE-E
           DISPLAY "W1=" WS-F " USE=" WS-USE-E
           MOVE "BBBB" TO F-REC
           WRITE F-REC
           MOVE WS-USE TO WS-USE-E
           DISPLAY "W2=" WS-F " USE=" WS-USE-E
           OPEN OUTPUT F WITH NO REWIND
           MOVE WS-USE TO WS-USE-E
           DISPLAY "REOPEN=" WS-F " USE=" WS-USE-E
           MOVE "CCCC" TO F-REC
           WRITE F-REC
           MOVE WS-USE TO WS-USE-E
           DISPLAY "W3=" WS-F " USE=" WS-USE-E
           CLOSE F WITH NO REWIND
           MOVE WS-USE TO WS-USE-E
           DISPLAY "CLOSE-NR=" WS-F " USE=" WS-USE-E
           CLOSE F WITH NO REWIND
           MOVE WS-USE TO WS-USE-E
           DISPLAY "CLOSE-NR2=" WS-F " USE=" WS-USE-E
           CLOSE F REEL
           MOVE WS-USE TO WS-USE-E
           DISPLAY "CLOSE-RL=" WS-F " USE=" WS-USE-E
           CLOSE F UNIT FOR REMOVAL
           MOVE WS-USE TO WS-USE-E
           DISPLAY "CLOSE-UR=" WS-F " USE=" WS-USE-E
           OPEN INPUT F WITH NO REWIND
           MOVE WS-USE TO WS-USE-E
           DISPLAY "IN-NR=" WS-F " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R1=" WS-F " " F-REC " USE=" WS-USE-E
           READ F AT END DISPLAY "R2 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R2=" WS-F " " F-REC " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R3=" WS-F " " F-REC " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R4=" WS-F " USE=" WS-USE-E
           READ F AT END DISPLAY "R5 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R5=" WS-F " USE=" WS-USE-E
           CLOSE F UNIT FOR REMOVAL
           MOVE WS-USE TO WS-USE-E
           DISPLAY "UNIT-FR=" WS-F " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "R6=" WS-F " USE=" WS-USE-E
           CLOSE F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "CLOSE=" WS-F " USE=" WS-USE-E
           OPEN INPUT F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "IN2=" WS-F " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "S1=" WS-F " " F-REC " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "S2=" WS-F " " F-REC " USE=" WS-USE-E
           READ F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "S3=" WS-F " " F-REC " USE=" WS-USE-E
           READ F AT END DISPLAY "S4 AT END RAN" END-READ
           MOVE WS-USE TO WS-USE-E
           DISPLAY "S4=" WS-F " USE=" WS-USE-E
           CLOSE F
           MOVE WS-USE TO WS-USE-E
           DISPLAY "CLOSE2=" WS-F " USE=" WS-USE-E
           EXIT PROGRAM.
       END PROGRAM PB1515OC.
      *>--- test
      *> id: pb1515_io_status_07_sharing_conflict
      *> rules: [GR-9.1.13.2-6, GR-14.9.27.4-11, GR-14.9.27.4-25, GR-9.1.13.9-1, GR-14.9.49.4-6, DOC-A.1-77, DOC-A.1-131]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1515SC.
      *> kb/Work PB1515. AN OPEN ... WITH NO REWIND THAT THE FILE
      *> SHARING RULES REFUSE ANSWERS '61', NEVER '07'. ISO 14.9.27.4
      *> GR11 gives '07' to an OPEN that SUCCEEDS with the NO REWIND
      *> phrase on a non-reel/unit medium (9.1.13.2 item 6); a request
      *> Table 19 prints as Unsuccessful open is "a file sharing
      *> conflict condition ... because an OPEN statement is attempted
      *> on a physical file and that physical file is already open by
      *> another file connector in a manner that conflicts with this
      *> request" (9.1.13.9 item 1), and "If the execution of the OPEN
      *> statement is unsuccessful, the file is not affected"
      *> (14.9.27.4 GR25). F and G are two connectors of one physical
      *> file. With no SHARING phrase and no SHARING clause GR23 leaves
      *> the sharing mode to the implementor, and docs/CONFORMANCE.md
      *> (DOC-A.1-77, DOC-A.1-131) defines it: OPEN INPUT opens SHARING
      *> WITH READ ONLY and OPEN OUTPUT SHARING WITH NO OTHER. Table 19
      *> then prints, for a request against the most restrictive
      *> existing mode and open mode: INPUT against OUTPUT with NO
      *> OTHER, Unsuccessful open; OUTPUT against any, Unsuccessful
      *> open; INPUT against INPUT with READ ONLY, Normal open.
      *> The file sharing mechanism is a COBOL-2002 addition, so this
      *> test starts at 2002. USE counts the Format 1 declarative's
      *> runs (14.9.49.4 GR6: after an unsuccessful operation).
      *>   OUT      00 USE 0  F creates the file, then holds it.
      *>   SHARE-1  61 USE 1  G INPUT WITH NO REWIND against F's OUTPUT.
      *>   CLOSE-NR 07 USE 1  F CLOSE WITH NO REWIND (Table 14 cell
      *>                      c,g) closes F and gives the file back.
      *>   G-NR     07 USE 1  the refused G is a closed connector
      *>                      still ("not affected"), so G's OPEN now
      *>                      succeeds and GR11 gives the '07'.
      *>   SHARE-2  61 USE 2  F OUTPUT WITH NO REWIND against G's
      *>                      INPUT: Unsuccessful open, so the file is
      *>                      not created anew and not emptied.
      *>   READ     00 AAAA   G still reads the record F wrote.
      *>   CLOSE    00 USE 2  G's plain CLOSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1515sc.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-F.
           SELECT G ASSIGN TO "pb1515sc.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-G.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-F PIC XX.
       01 WS-G PIC XX.
       01 WS-USE PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IO-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F G.
       IO-ERR-P.
           ADD 1 TO WS-USE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "OUT=" WS-F " USE=" WS-USE
           OPEN INPUT G WITH NO REWIND
           DISPLAY "SHARE-1=" WS-G " USE=" WS-USE
           CLOSE F WITH NO REWIND
           DISPLAY "CLOSE-NR=" WS-F " USE=" WS-USE
           OPEN INPUT G WITH NO REWIND
           DISPLAY "G-NR=" WS-G " USE=" WS-USE
           OPEN OUTPUT F WITH NO REWIND
           DISPLAY "SHARE-2=" WS-F " USE=" WS-USE
           READ G
           DISPLAY "READ=" WS-G " " G-REC " USE=" WS-USE
           CLOSE G
           DISPLAY "CLOSE=" WS-G " USE=" WS-USE
           GOBACK.
       END PROGRAM PB1515SC.
      *>--- test
      *> id: pb1515_io_warning_07_raises_ec
      *> rules: [GR-9.1.13.2-6, GR-14.9.49.4-3, GR-14.9.6.4-1, GR-14.9.6.4-3, GR-7.3.25.4-4, DOC-A.1-103]
      *> accept: [2023]
      *> portable: unverified
      *>---
       >>TURN EC-I-O-WARNING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1515EW.
      *> kb/Work PB1515. THE EXCEPTION CONDITION I-O STATUS '07'
      *> RAISES, AND WHICH STATEMENTS RAISE IT. ISO 9.1.13.1: "The
      *> exception-name for successful completion with an I-O status
      *> value that is not '00' is EC-I-O-WARNING", and "If ... the
      *> I-O status value starts with a '0' and the second character
      *> is not '0', the associated exception condition is set to
      *> exist"; 7.3.25.4 GR4 turns it on only by naming it, which the
      *> directive above does. The Format 3 declarative below
      *> (14.9.49.4 GR3 e, a level-3 exception-name with no file-name)
      *> then runs after every statement that leaves a '0x' other than
      *> '00' - and after no other. '07' is set by OPEN and CLOSE alone
      *> (9.1.13.2 item 6, Annex E.2 item 16), so only those statements
      *> can run it, whether or not the file has a FILE STATUS clause
      *> (G has none) and whether or not the statement succeeded.
      *> EVERY EXPECTED VALUE IS COMPUTED FROM THOSE RULES. W counts
      *> the declarative's runs:
      *>   OUT      00 W 0  OPEN OUTPUT, no phrase: '00' raises nothing.
      *>   WRITE    00 W 0  a successful WRITE leaves '00'.
      *>   CLOSE-NR 07 W 1  CLOSE WITH NO REWIND on a file that is not
      *>                    on a reel/unit medium (Table 14 cell c,g).
      *>   IN-NR    07 W 2  OPEN INPUT WITH NO REWIND (14.9.27.4 GR11).
      *>   READ     00 W 2  a READ leaves '00'; the OPEN's '07' is gone.
      *>   REEL     07 W 3  CLOSE REEL, the file stays open (GR3 e).
      *>   CLOSE    00 W 3  a plain CLOSE.
      *>   NR-NOTOP 42 W 3  CLOSE WITH NO REWIND of a file that is not
      *>                    open: unsuccessful (14.9.6.4 GR1), an
      *>                    EC-I-O-LOGIC-ERROR condition and NOT a
      *>                    warning, so this declarative does not run
      *>                    and F's FILE STATUS clause equips the
      *>                    program to see the failure, so the run
      *>                    unit continues (9.1.13.1 leaves the action
      *>                    to the implementor: DOC-A.1-103).
      *>   G-OUT-NR 07 W 4  G has no FILE STATUS clause: the exception
      *>                    still exists and the declarative still runs;
      *>                    only the status item is missing, so F's
      *>                    item is unchanged and shown for the proof.
      *>   G-UNIT   W 5     CLOSE UNIT FOR REMOVAL, the file stays open.
      *>   G-CLOSE  W 6     CLOSE WITH NO REWIND, the file is closed.
      *>   G-PLAIN  W 6     a plain OPEN INPUT and a plain CLOSE of G
      *>                    leave '00' and raise nothing.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1515ew.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-F.
           SELECT G ASSIGN TO "pb1515ewg.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       FD G.
       01 G-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 WS-F PIC XX.
       01 WS-W PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       WARN SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
       WARN-P.
           ADD 1 TO WS-W.
           DISPLAY "DECL " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT F
           DISPLAY "OUT=" WS-F " W=" WS-W
           MOVE "AAAA" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE=" WS-F " W=" WS-W
           CLOSE F WITH NO REWIND
           DISPLAY "CLOSE-NR=" WS-F " W=" WS-W
           OPEN INPUT F WITH NO REWIND
           DISPLAY "IN-NR=" WS-F " W=" WS-W
           READ F
           DISPLAY "READ=" WS-F " " F-REC " W=" WS-W
           CLOSE F REEL
           DISPLAY "REEL=" WS-F " W=" WS-W
           CLOSE F
           DISPLAY "CLOSE=" WS-F " W=" WS-W
           CLOSE F WITH NO REWIND
           DISPLAY "NR-NOTOPEN=" WS-F " W=" WS-W
           OPEN OUTPUT G WITH NO REWIND
           DISPLAY "G-OUT-NR F=" WS-F " W=" WS-W
           MOVE "BBBB" TO G-REC
           WRITE G-REC
           CLOSE G UNIT FOR REMOVAL
           DISPLAY "G-UNIT W=" WS-W
           CLOSE G WITH NO REWIND
           DISPLAY "G-CLOSE W=" WS-W
           OPEN INPUT G
           CLOSE G
           DISPLAY "G-PLAIN W=" WS-W
           GOBACK.
       END PROGRAM PB1515EW.
