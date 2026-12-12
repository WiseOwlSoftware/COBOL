      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb316-open-sharing-group-below-2002
      *> rules: [FMT-14.9.27.2]
      *> portable: unverified
      *>---
      *> kb/Work PB316 - the edition gate on the OPEN SHARING phrase, in
      *> the MULTI-GROUP form. The phrase is a COBOL-2002 introduction
      *> (ISO 14.9.27); it is superset-parsed at every edition and gated
      *> after binding, and since PB316 each repeated group carries its
      *> own phrase - so the gate has to see a phrase that is NOT on the
      *> statement's first group. negative/sharing_below_2002 covers the
      *> file control SHARING clause; this covers the OPEN phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB316GATE85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb316g1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F2 ASSIGN TO "pb316g2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1 OUTPUT SHARING WITH NO OTHER F2.
           STOP RUN.
      *>--- test
      *> id: l1_open_status_updated
      *> rules: [GR-14.9.27.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.4 GR1 — "The execution of the OPEN statement
      *> causes the value of the I-O status associated with file-name-1
      *> to be updated to one of the values in 9.1.13, I-O status."
      *> The rule is an INVARIANT over every OPEN outcome, so the
      *> program drives four structurally different OPEN executions and
      *> shows the §2023:9.1.13 value each one left behind. Every expected
      *> value is stated outright by the standard:
      *>   A-OUT    OPEN OUTPUT, file absent. Table 18 (GR4): "Open
      *>            causes the file to be created" — successful with no
      *>            further information ⇒ §2023:9.1.13.2 GR1, '00'.
      *>   A-AGAIN  OPEN on a connector already open. GR2: "the
      *>            execution of the OPEN statement is unsuccessful and
      *>            the I-O status … is set to '41'" (= §2023:9.1.13.7 item
      *>            1). GR25: "the file is not affected", so the CLOSE
      *>            that follows still succeeds.
      *>   B-IN     OPEN INPUT, file absent, NOT optional. §2023:9.1.13.6
      *>            item 5: "an OPEN statement with the INPUT, I-O, or
      *>            EXTEND phrase is attempted on a file that is not
      *>            described as optional and the physical file is not
      *>            present" ⇒ '35'. Table 18 INPUT/unavailable: "Open
      *>            is unsuccessful".
      *>   C-IN     OPEN INPUT, file absent, OPTIONAL. §2023:9.1.13.2 item
      *>            4a ⇒ '05'.
      *>   A-IN     OPEN INPUT of the now-existing file ⇒ '00'.
      *> Four distinct outcomes, four §2023:9.1.13 values, none of them the
      *> stale content of the FILE STATUS item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "l1opn01a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "l1opn01b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT OPTIONAL FC ASSIGN TO "l1opn01c.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-C.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 A-REC PIC X(6).
       FD FB.
       01 B-REC PIC X(6).
       FD FC.
       01 C-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       01 ST-C PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FA
           DISPLAY "A-OUT=" ST-A
           OPEN OUTPUT FA
           DISPLAY "A-AGAIN=" ST-A
           CLOSE FA
           DISPLAY "A-CLOSE=" ST-A
           OPEN INPUT FB
           DISPLAY "B-IN=" ST-B
           OPEN INPUT FC
           DISPLAY "C-IN=" ST-C
           CLOSE FC
           DISPLAY "C-CLOSE=" ST-C
           OPEN INPUT FA
           DISPLAY "A-IN=" ST-A
           CLOSE FA
           DISPLAY "A-CLOSE2=" ST-A
           EXIT PROGRAM.
       END PROGRAM L1OPN01.
      *>--- test
      *> id: l1_open_position_input_io
      *> rules: [GR-14.9.27.4-14]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.4 GR14 — "When the organization of the file
      *> referenced by file-name-1 is sequential or relative and the
      *> INPUT or I-O phrase is specified in the OPEN statement, the
      *> file position indicator for that file connector is set to 1.
      *> When the organization is indexed, the file position indicator
      *> is set to the characters that have the lowest ordinal position
      *> in the collating sequence associated with the file, and the
      *> prime record key is established as the key of reference."
      *> Three organizations, both phrases the rule names.
      *> SEQUENTIAL / RELATIVE, "set to 1". §2023:14.9.30.4 GR21b: "If the
      *> file position indicator was established by a prior successful
      *> OPEN or START statement, the first existing record that is
      *> selected is made available" — so a position of 1 shows as the
      *> FIRST record. Q1/Q2 walk two records; Q3 re-opens and gets the
      *> FIRST one again (the OPEN reset the indicator, it did not
      *> resume); Q4 does the same through the I-O phrase. R1/R2/R3 are
      *> the relative twin, and §2023:14.9.30.4 GR25 moves the relative
      *> record number of the record made available into the RELATIVE
      *> KEY item, so the indicator's value is printed outright: 0001.
      *> INDEXED, "lowest ordinal position … and the prime record key
      *> is established as the key of reference". The three records are
      *> WRITTEN K005, K003, K007 — out of prime order, which
      *> §2023:14.9.51.4 GR39 permits in dynamic access — so "first written"
      *> and "lowest key" differ. X1 = K003 is the lowest prime key.
      *> The alternate key values are A on K005, C on K003, B on K007,
      *> so the two orderings are different sequences. A START on the
      *> alternate makes it the key of reference (§2023:14.9.41.4 GR16) and
      *> the walk follows alternate order: K007 (B) then K003 (C).
      *> After CLOSE and a fresh OPEN INPUT the walk is K003 then K005
      *> — prime order — which is only true if the OPEN re-established
      *> the PRIME key as the key of reference; under the alternate the
      *> first two would be K005 (A) then K007 (B).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN14.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FQ ASSIGN TO "l1opn14q.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-Q.
           SELECT FR ASSIGN TO "l1opn14r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS ST-R.
           SELECT FX ASSIGN TO "l1opn14x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               ALTERNATE RECORD KEY IS X-ALT
               FILE STATUS IS ST-X.
       DATA DIVISION.
       FILE SECTION.
       FD FQ.
       01 Q-REC PIC X(6).
       FD FR.
       01 R-REC.
          05 R-VAL PIC X(6).
       FD FX.
       01 X-REC.
          05 X-KEY PIC X(4).
          05 X-ALT PIC X(1).
          05 X-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 RK   PIC 9(4).
       01 ST-Q PIC XX.
       01 ST-R PIC XX.
       01 ST-X PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ---- sequential organization -----------------------------
           OPEN OUTPUT FQ
           MOVE "SEQ001" TO Q-REC
           WRITE Q-REC
           MOVE "SEQ002" TO Q-REC
           WRITE Q-REC
           MOVE "SEQ003" TO Q-REC
           WRITE Q-REC
           CLOSE FQ
           OPEN INPUT FQ
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q1=" Q-REC
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q2=" Q-REC
           CLOSE FQ
           OPEN INPUT FQ
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q3=" Q-REC
           CLOSE FQ
           OPEN I-O FQ
           READ FQ AT END CONTINUE END-READ
           DISPLAY "Q4=" Q-REC
           CLOSE FQ
      *> ---- relative organization -------------------------------
           OPEN OUTPUT FR
           MOVE 1 TO RK
           MOVE "REL001" TO R-VAL
           WRITE R-REC
           MOVE 2 TO RK
           MOVE "REL002" TO R-VAL
           WRITE R-REC
           MOVE 3 TO RK
           MOVE "REL003" TO R-VAL
           WRITE R-REC
           CLOSE FR
           OPEN INPUT FR
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "R1=" RK " " R-VAL
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "R2=" RK " " R-VAL
           CLOSE FR
           OPEN I-O FR
           READ FR NEXT AT END CONTINUE END-READ
           DISPLAY "R3=" RK " " R-VAL
           CLOSE FR
      *> ---- indexed organization --------------------------------
           OPEN OUTPUT FX
           MOVE "K005" TO X-KEY
           MOVE "A" TO X-ALT
           MOVE "V05" TO X-VAL
           WRITE X-REC
           MOVE "K003" TO X-KEY
           MOVE "C" TO X-ALT
           MOVE "V03" TO X-VAL
           WRITE X-REC
           MOVE "K007" TO X-KEY
           MOVE "B" TO X-ALT
           MOVE "V07" TO X-VAL
           WRITE X-REC
           CLOSE FX
           OPEN INPUT FX
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X1=" X-KEY
           MOVE "B" TO X-ALT
           START FX KEY IS EQUAL TO X-ALT
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XSTART=" ST-X
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X2=" X-KEY
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X3=" X-KEY
           CLOSE FX
           OPEN INPUT FX
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X4=" X-KEY
           READ FX NEXT AT END CONTINUE END-READ
           DISPLAY "X5=" X-KEY
           CLOSE FX
           GOBACK.
       END PROGRAM L1OPN14.
      *>--- test
      *> id: l1c11_sharing_every_device_shareable
      *> rules: [GR-14.9.27.4-21, DOC-A.1-52, DOC-A.1-76]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:9.1.15 (A.1 item 76) — which devices allow concurrent
      *>   access: documented choice "all of them" (PRINTER and DISK
      *>   name one shareable host file)
      *> Rule: "A shared physical file shall reside on a device that
      *>   allows concurrent access to the file. The implementor shall
      *>   specify which devices allow concurrent access to a physical
      *>   file."
      *>   cite.py --check 9.1.15 "The implementor shall specify which
      *>   devices allow concurrent access to a physical file"
      *>   -> OK  §2023:9.1.15   (Sharing mode)
      *>   cite.py --check 9.1.15 "The sharing with all other mode
      *>   allows concurrent access to a physical file through other
      *>   file connectors specifying input, I-O, or extend mode"
      *>   -> OK  §2023:9.1.15 GR3  (Sharing mode)
      *>   cite.py --check 9.1.15 "Associating this file connector with
      *>   the physical file will be unsuccessful if the physical file
      *>   is currently open through other file connectors"
      *>   -> OK  §2023:9.1.15 GR1  (Sharing mode)
      *>   cite.py --check 9.1.13.9 "I-O status = 61"
      *>   -> OK  §2023:9.1.13.9 GR1
      *> Documented choice (docs/CONFORMANCE.md DOC-A.1-76): every
      *> physical file allows concurrent access; ASSIGN TO PRINTER "f"
      *> and ASSIGN TO DISK "f" are the same shareable file (DOC-A.1-71
      *> makes the class word select nothing further).
      *> (LOCK MODE accompanies SHARING WITH ALL OTHER, as §2023:14.9.27.3
      *> SR8 requires: cite.py --check 14.9.27.3 "the LOCK MODE clause
      *> shall be specified in the file control entry for file-name-1"
      *> -> OK  §2023:14.9.27.3 SR8  (Syntax rules))
      *> Derivation:
      *>   PR-OPEN=00   OPEN OUTPUT of the PRINTER-class connector.
      *>   DK-OPEN=00   OPEN EXTEND of the DISK-class connector while
      *>                the first is open: both ALL OTHER, the device is
      *>                shareable, so rule 3) admits it (a device not
      *>                allowing concurrent access could not be shared).
      *>   EX-OPEN=61   a NO OTHER OPEN while the file is open through
      *>                other connectors is unsuccessful: 61.
      *>   PR-W=00      PRN01 written through the PRINTER connector,
      *>   DK-W=00      then (after PR is closed) DSK01 is appended
      *>                through the DISK connector.
      *>   EX-OPEN=00   the NO OTHER connector alone opens.
      *>   EX-R=PRN01   both records are in ONE physical file, in the
      *>   EX-R=DSK01   order written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C11L.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-PR ASSIGN TO PRINTER "L1C11L.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS PR-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-DK ASSIGN TO DISK "L1C11L.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS DK-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT F-EX ASSIGN TO DISK "L1C11L.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS EX-ST
               SHARING WITH NO OTHER.
       DATA DIVISION.
       FILE SECTION.
       FD F-PR.
       01 PR-REC PIC X(5).
       FD F-DK.
       01 DK-REC PIC X(5).
       FD F-EX.
       01 EX-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 PR-ST PIC XX.
       01 DK-ST PIC XX.
       01 EX-ST PIC XX.
       01 W-EOF PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-PR.
           DISPLAY "PR-OPEN=" PR-ST.
           OPEN EXTEND F-DK.
           DISPLAY "DK-OPEN=" DK-ST.
           OPEN INPUT F-EX.
           DISPLAY "EX-OPEN=" EX-ST.
           CLOSE F-DK.
           MOVE "PRN01" TO PR-REC.
           WRITE PR-REC.
           DISPLAY "PR-W=" PR-ST.
           CLOSE F-PR.
           OPEN EXTEND F-DK.
           MOVE "DSK01" TO DK-REC.
           WRITE DK-REC.
           DISPLAY "DK-W=" DK-ST.
           CLOSE F-DK.
           OPEN INPUT F-EX.
           DISPLAY "EX-OPEN=" EX-ST.
           MOVE "N" TO W-EOF.
           PERFORM UNTIL W-EOF = "Y"
               READ F-EX
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END DISPLAY "EX-R=" EX-REC
               END-READ
           END-PERFORM.
           CLOSE F-EX.
           GOBACK.
       END PROGRAM L1C11L.
      *>--- test
      *> id: pb370_open_unsuccessful_order
      *> rules: [GR-14.9.27.4-25]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.4 GR25: "If the execution of the OPEN statement is
      *> unsuccessful, the file is not affected and the following
      *> actions take place in the following order:
      *>   a) A value is placed in the I-O status associated with
      *>      file-name to indicate the condition that caused the OPEN
      *>      statement to be unsuccessful.
      *>   b) If it is enabled, the level-3 EC-I-O exception condition
      *>      associated with the I-O status value is set to exist.
      *>   c) If the OPEN statement is specified in
      *>      imperative-statement-1 in an exception-checking PERFORM
      *>      statement and there is an applicable WHEN phrase in that
      *>      PERFORM statement, then
      *>      execution continues according to the rules for that WHEN
      *>      phrase. No applicable USE declarative is executed.
      *>   d) Any applicable USE FOR EXCEPTION or USE AFTER EXCEPTION
      *>      procedure is executed as specified for the rules for the
      *>      USE statement."
      *> FN and FM are absent and not OPTIONAL, so OPEN INPUT is '35'
      *> (§2023:9.1.13.6 GR5), a fatal EC-I-O-PERMANENT-ERROR (§2023:9.1.13.1).
      *>   L1  checking OFF: a) '35', then d) the format 1 USE for FN
      *>       (F1-USE 35). b) does not apply ("If it is enabled").
      *>   L2  checking ON, FM: a), b) EC-I-O-PERMANENT-ERROR, d) the
      *>       format 3 USE (F3-USE 35 EC-I-O-PERMANENT-ERROR); its
      *>       RESUME AT NEXT STATEMENT continues past the fatal
      *>       condition (§2023:14.6.13.1.3 GR5 NOTE 2).
      *>   L3  checking ON, FN inside an exception-checking PERFORM: a),
      *>       b), then c) - the WHEN body runs (WHEN 35 + the status)
      *>       and the format 1 USE for FN, which d) would otherwise
      *>       run, does NOT. The WHEN body ends with STOP RUN:
      *>       §2023:14.6.13.1.3 GR4 would terminate the run unit abnormally
      *>       after it for this fatal condition.
      *> "The file is not affected": the failed OPEN INPUT of L1 does
      *> not create FN, so L3's OPEN of the same file is '35' again.
      *> (The destructive direction - a '61' sharing refusal leaves the
      *> file's content intact - is
      *> conformance:cases/12.4.5.15-SHARING/pb321_table19_open_arbitration.) The
      *> exception-checking PERFORM is a COBOL-2023 introduction
      *> (perform-exception-checking-2023), so this golden runs at 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370OU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FN ASSIGN TO "pb370ou-absent-n.dat"
               FILE STATUS IS STN.
           SELECT FM ASSIGN TO "pb370ou-absent-m.dat"
               FILE STATUS IS STM.
       DATA DIVISION.
       FILE SECTION.
       FD FN.
       01 RN PIC X(5).
       FD FM.
       01 RM PIC X(5).
       WORKING-STORAGE SECTION.
       01 STN PIC XX.
       01 STM PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-FN SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FN.
       D-FN-P.
           DISPLAY "F1-USE " STN.
       D-EC SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       D-EC-P.
           DISPLAY "F3-USE " STM " " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN INPUT FN
           DISPLAY "L1 " STN
           >>TURN EC-I-O CHECKING ON
           OPEN INPUT FM
           DISPLAY "L2 " STM
           MOVE SPACES TO STN
           PERFORM
               OPEN INPUT FN
           WHEN EC-I-O-PERMANENT-ERROR
               DISPLAY "WHEN " STN " " FUNCTION EXCEPTION-STATUS
               GOBACK
           END-PERFORM
           DISPLAY "L3 NOT REACHED"
           GOBACK.
       END PROGRAM PB370OU.
      *>--- test
      *> id: pb327_national_fd_record
      *> rules: [GR-14.9.27.4-5]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> kb/Work PB327 - A NATIONAL LEAF IN AN FD RECORD. 13.18.60.4 GR8
      *> leaves a national character's storage size to the implementor
      *> ("National characters shall be represented in the storage of
      *> the computer as characters of a uniform size equal to or a
      *> multiple of the size of characters in the computer's
      *> alphanumeric character set") and WiseOwl COBOL pins TWO bytes,
      *> UTF-16BE, high-order first (determination D-N1). So S-REC is
      *> an EIGHT-byte record: three national positions (six bytes)
      *> then two alphanumeric ones. The secondary 01 S-BYTES shares
      *> that area (9.1.2 - records are aligned on its leftmost byte),
      *> so ORD over each of its positions reads the record image BYTE
      *> BY BYTE: a one-byte-per-position layout would put "A" at
      *> byte 1 and a little-endian pair would put it at byte 1 too,
      *> so the 001/066 pair pins BOTH the width and the order.
      *> The EXTERNAL leg is 14.9.27.4 GR5's guarantee - "If the file
      *> connector associated with file-name-1 is an external file
      *> connector, there is only one record area associated with the
      *> file connector for the run unit" - which places NO restriction
      *> on the record's categories or usages: the called program
      *> WRITEs through the SAME connector and the SAME record area,
      *> and both records come back in order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB327FD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb327sf.dat".
           SELECT EF ASSIGN TO "pb327ef.dat".
       DATA DIVISION.
       FILE SECTION.
       FD SF.
       01 S-REC.
          05 S-N PIC N(3).
          05 S-X PIC X(2).
       01 S-BYTES PIC X(8).
       FD EF IS EXTERNAL.
       01 E-REC.
          05 E-N PIC N(2).
       WORKING-STORAGE SECTION.
       01 W-I PIC 99.
       01 W-O PIC 9(3).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SF.
           MOVE N"AB" TO S-N.
           MOVE "YZ" TO S-X.
           WRITE S-REC.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "N=[" S-N "] X=[" S-X "]".
           PERFORM VARYING W-I FROM 1 BY 1 UNTIL W-I > 8
               MOVE FUNCTION ORD(S-BYTES(W-I:1)) TO W-O
               DISPLAY "B" W-I "=" W-O
           END-PERFORM.
           CLOSE SF.
           OPEN OUTPUT EF.
           MOVE N"PQ" TO E-N.
           WRITE E-REC.
           CALL "PB327FDB".
           CLOSE EF.
           OPEN INPUT EF.
           READ EF AT END DISPLAY "EOF1".
           DISPLAY "E1=[" E-N "]".
           READ EF AT END DISPLAY "EOF2".
           DISPLAY "E2=[" E-N "]".
           CLOSE EF.
           GOBACK.
       END PROGRAM PB327FD.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB327FDB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EF ASSIGN TO "pb327ef.dat".
       DATA DIVISION.
       FILE SECTION.
       FD EF IS EXTERNAL.
       01 O-REC.
          05 O-N PIC N(2).
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"RS" TO O-N.
           WRITE O-REC.
       END PROGRAM PB327FDB.
      *>--- test
      *> id: l1_open_not_open_statements
      *> rules: [GR-14.9.27.4-6, GR-14.9.35.4-3, GR-14.9.51.4-1]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.4 GR6 — "When a file connector is not open, no
      *> statement shall be executed that references the associated
      *> file-name, either explicitly or implicitly, except for a MERGE
      *> or SORT statement with the USING or GIVING phrase, the COMMIT
      *> and ROLLBACK statements, a DELETE FILE statement, or an OPEN
      *> statement."
      *> The rule prohibits the PROGRAM; an implementation honours it by
      *> giving each forbidden statement that statement's §2023:9.1.13.7
      *> logic-error status and leaving the file alone. F is never
      *> opened before the four attempts below; the expected values are
      *> quoted from §2023:9.1.13.7:
      *>   CLOSE   item 2 — "A CLOSE or UNLOCK statement is attempted
      *>           for a file connector that is not in an open mode" =
      *>           '42'.
      *>   READ    item 7 — "a READ or START statement … referencing a
      *>           file connector that is not open in the input or I-O
      *>           mode" = '47'.
      *>   WRITE   item 8a — access mode sequential, "the file connector
      *>           is not open in the extend or output mode" = '48'.
      *>   REWRITE item 9 — "a DELETE RECORD or REWRITE statement …
      *>           referencing a file connector that is not open in the
      *>           I-O mode" = '49'. (Item 3's '43' presupposes an OPEN
      *>           connector whose LAST I-O statement was not a
      *>           successful READ; with no open mode at all only item
      *>           9 applies, so §2023:9.1.13.1's "if more than one value
      *>           applies" tie-break is not reached.) §2023:14.9.35.4 GR3
      *>           states the same value outright, without needing the
      *>           elimination: "If the open mode is some other value
      *>           or the file is not open, the I-O status in the
      *>           rewrite file connector is set to '49'".
      *> Then the EXEMPT statement: OPEN is the one verb the rule
      *> permits on a not-open connector, and it succeeds ('00',
      *> §2023:9.1.13.2 GR1). The read-back proves the file holds exactly
      *> the ONE record written after that OPEN. The one forbidden
      *> statement that could have added a record is the WRITE, and its
      *> own rule says it did not — §2023:14.9.51.4 GR15: "If the execution
      *> of a WRITE statement is unsuccessful, the write operation does
      *> not take place, the content of the record area is unaffected".
      *> (§2023:14.9.27.4 GR25 is NOT the authority for this: its stem is
      *> scoped to "If the execution of the OPEN statement is
      *> unsuccessful", and none of the four forbidden statements is an
      *> OPEN.) The trailing '10' is §2023:9.1.13.4 GR1a — "NEXT was
      *> specified or implied and the end of the physical file has been
      *> reached".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1opn06.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> Nothing has opened F.
           CLOSE F
           DISPLAY "CLOSE=" ST
           READ F AT END CONTINUE END-READ
           DISPLAY "READ=" ST
           WRITE F-REC
           DISPLAY "WRITE=" ST
           REWRITE F-REC
           DISPLAY "REWRITE=" ST
      *> The exempt statement.
           OPEN OUTPUT F
           DISPLAY "OPEN=" ST
           MOVE "REALREC1" TO F-REC
           WRITE F-REC
           DISPLAY "WRITE2=" ST
           CLOSE F
           DISPLAY "CLOSE2=" ST
      *> Exactly one record is in the file.
           OPEN INPUT F
           DISPLAY "REOPEN=" ST
           READ F AT END CONTINUE END-READ
           DISPLAY "REC1=" F-REC
           READ F AT END CONTINUE END-READ
           DISPLAY "EOF=" ST
           CLOSE F
           EXIT PROGRAM.
       END PROGRAM L1OPN06.
      *>--- test
      *> id: l1_table20_indexed
      *> rules: [GR-14.9.27.4-8, GR-14.9.35.4-3, GR-14.9.41.4-1]
      *> accept: [2002, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.27.4 GR8 — "In Table 20, Permissible I-O statements
      *> by access mode and open mode, 'X' at an intersection indicates
      *> that the specified statement, used in the access mode given
      *> for that row, may be used with the open mode given at the top
      *> of the column."
      *> This program walks Table 20 for the INDEXED organization;
      *> l1_table20_seq_relative.cob walks it for SEQUENTIAL and
      *> RELATIVE. Every X cell is exercised and shall report success;
      *> every BLANK cell is exercised and shall report the status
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
      *> The Random row's START cells are blank in every column:
      *> §2023:14.9.41.3 SR1 rejects that at compile time (see
      *> conformance:cases/14.9.27-OPEN/pb325-start-random-access).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1TB20B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XS ASSIGN TO "l1tb20b-xs.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST-S.
           SELECT XR ASSIGN TO "l1tb20b-xr.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XR-KEY
               FILE STATUS IS ST-R.
           SELECT XV ASSIGN TO "l1tb20b-xv.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XV-KEY
               FILE STATUS IS ST-V.
       DATA DIVISION.
       FILE SECTION.
       FD XS.
       01 XS-REC.
          05 XS-KEY PIC X(4).
          05 XS-VAL PIC X(3).
       FD XR.
       01 XR-REC.
          05 XR-KEY PIC X(4).
          05 XR-VAL PIC X(3).
       FD XV.
       01 XV-REC.
          05 XV-KEY PIC X(4).
          05 XV-VAL PIC X(3).
       WORKING-STORAGE SECTION.
       01 ST-S PIC XX.
       01 ST-R PIC XX.
       01 ST-V PIC XX.
       PROCEDURE DIVISION.
       MAIN.
      *> ================= INDEXED organization, ACCESS SEQUENTIAL
           OPEN OUTPUT XS
           DISPLAY "XS-O-OPEN=" ST-S
           MOVE "K001" TO XS-KEY
           MOVE "V01" TO XS-VAL
           WRITE XS-REC
           DISPLAY "XS-O-W=" ST-S
           MOVE "K002" TO XS-KEY
           MOVE "V02" TO XS-VAL
           WRITE XS-REC
           DISPLAY "XS-O-W2=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-O-R=" ST-S
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-O-ST=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-O-RW=" ST-S
           DELETE XS RECORD
           DISPLAY "XS-O-D=" ST-S
           CLOSE XS
           OPEN INPUT XS
           DISPLAY "XS-I-OPEN=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-I-R=" ST-S
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-I-ST=" ST-S
           WRITE XS-REC
           DISPLAY "XS-I-W=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-I-RW=" ST-S
           DELETE XS RECORD
           DISPLAY "XS-I-D=" ST-S
           CLOSE XS
           OPEN I-O XS
           DISPLAY "XS-IO-OPEN=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-IO-R=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-IO-RW=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-IO-R2=" ST-S
           DELETE XS RECORD
           DISPLAY "XS-IO-D=" ST-S
           MOVE "K001" TO XS-KEY
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-IO-ST=" ST-S
           WRITE XS-REC
           DISPLAY "XS-IO-W=" ST-S
           CLOSE XS
           OPEN EXTEND XS
           DISPLAY "XS-E-OPEN=" ST-S
           MOVE "K003" TO XS-KEY
           MOVE "V03" TO XS-VAL
           WRITE XS-REC
           DISPLAY "XS-E-W=" ST-S
           READ XS AT END CONTINUE END-READ
           DISPLAY "XS-E-R=" ST-S
           START XS KEY IS EQUAL TO XS-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XS-E-ST=" ST-S
           REWRITE XS-REC
           DISPLAY "XS-E-RW=" ST-S
           DELETE XS RECORD
           DISPLAY "XS-E-D=" ST-S
           CLOSE XS
      *> ================= INDEXED organization, ACCESS RANDOM
           OPEN OUTPUT XR
           DISPLAY "XR-O-OPEN=" ST-R
           MOVE "K001" TO XR-KEY
           MOVE "V01" TO XR-VAL
           WRITE XR-REC
           DISPLAY "XR-O-W=" ST-R
           MOVE "K002" TO XR-KEY
           MOVE "V02" TO XR-VAL
           WRITE XR-REC
           DISPLAY "XR-O-W2=" ST-R
           READ XR
           DISPLAY "XR-O-R=" ST-R
           REWRITE XR-REC
           DISPLAY "XR-O-RW=" ST-R
           DELETE XR RECORD
           DISPLAY "XR-O-D=" ST-R
           CLOSE XR
           OPEN INPUT XR
           DISPLAY "XR-I-OPEN=" ST-R
           MOVE "K001" TO XR-KEY
           READ XR
           DISPLAY "XR-I-R=" ST-R
           WRITE XR-REC
           DISPLAY "XR-I-W=" ST-R
           REWRITE XR-REC
           DISPLAY "XR-I-RW=" ST-R
           DELETE XR RECORD
           DISPLAY "XR-I-D=" ST-R
           CLOSE XR
           OPEN I-O XR
           DISPLAY "XR-IO-OPEN=" ST-R
           MOVE "K001" TO XR-KEY
           READ XR
           DISPLAY "XR-IO-R=" ST-R
           REWRITE XR-REC
           DISPLAY "XR-IO-RW=" ST-R
           MOVE "K003" TO XR-KEY
           MOVE "V03" TO XR-VAL
           WRITE XR-REC
           DISPLAY "XR-IO-W=" ST-R
           MOVE "K002" TO XR-KEY
           DELETE XR RECORD
           DISPLAY "XR-IO-D=" ST-R
           CLOSE XR
      *> ================= INDEXED organization, ACCESS DYNAMIC
           OPEN OUTPUT XV
           DISPLAY "XV-O-OPEN=" ST-V
           MOVE "K001" TO XV-KEY
           MOVE "V01" TO XV-VAL
           WRITE XV-REC
           DISPLAY "XV-O-W=" ST-V
           MOVE "K002" TO XV-KEY
           MOVE "V02" TO XV-VAL
           WRITE XV-REC
           DISPLAY "XV-O-W2=" ST-V
           READ XV
           DISPLAY "XV-O-R=" ST-V
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XV-O-ST=" ST-V
           REWRITE XV-REC
           DISPLAY "XV-O-RW=" ST-V
           DELETE XV RECORD
           DISPLAY "XV-O-D=" ST-V
           CLOSE XV
           OPEN INPUT XV
           DISPLAY "XV-I-OPEN=" ST-V
           MOVE "K001" TO XV-KEY
           READ XV
           DISPLAY "XV-I-R=" ST-V
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XV-I-ST=" ST-V
           WRITE XV-REC
           DISPLAY "XV-I-W=" ST-V
           REWRITE XV-REC
           DISPLAY "XV-I-RW=" ST-V
           DELETE XV RECORD
           DISPLAY "XV-I-D=" ST-V
           CLOSE XV
           OPEN I-O XV
           DISPLAY "XV-IO-OPEN=" ST-V
           MOVE "K001" TO XV-KEY
           READ XV
           DISPLAY "XV-IO-R=" ST-V
           REWRITE XV-REC
           DISPLAY "XV-IO-RW=" ST-V
           MOVE "K003" TO XV-KEY
           MOVE "V03" TO XV-VAL
           WRITE XV-REC
           DISPLAY "XV-IO-W=" ST-V
           MOVE "K001" TO XV-KEY
           START XV KEY IS EQUAL TO XV-KEY
               INVALID KEY CONTINUE
           END-START
           DISPLAY "XV-IO-ST=" ST-V
           MOVE "K002" TO XV-KEY
           DELETE XV RECORD
           DISPLAY "XV-IO-D=" ST-V
           CLOSE XV
           GOBACK.
       END PROGRAM L1TB20B.
      *>--- test
      *> id: pb325-start-random-access
      *> rules: [GR-14.9.27.4-8, SR-14.9.41.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB325 - ISO 14.9.27.4 GR8, Table 20 "Permissible I-O statements by access mode and open mode":
      *> the Random row's START cells are BLANK in every one of the four open-mode columns, so no open mode makes a
      *> START legal on an ACCESS RANDOM connector. The blank row is not a run-time status - unlike WRITE's item-8
      *> '48' and REWRITE/DELETE's item-9 '49', 9.1.13.7 names no status for it - because 14.9.41.3 SR1 removes the
      *> statement at COMPILE time: "The access mode of the file referenced by file-name-1 shall be either
      *> sequential or dynamic."  KeyedIoBinder.BindStart screens it with COBOL0862.
      *> BOTH keyed organizations are exercised: the screen sits before the organization split, so a
      *> one-organization fixture would not show that the relative arm is covered too.
      *> The reachable cells of the same table are walked by conformance:cases/9.1.13.2-Successful-completion/l1_table20_seq_relative and
      *> conformance:cases/14.9.27-OPEN/l1_table20_indexed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB325STRTRND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXR ASSIGN TO "pb325strtrnd-x.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IXR-KEY.
           SELECT RLR ASSIGN TO "pb325strtrnd-r.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RLR-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD IXR.
       01 IXR-REC.
          05 IXR-KEY PIC X(4).
          05 IXR-VAL PIC X(4).
       FD RLR.
       01 RLR-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 RLR-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT IXR.
           START IXR KEY IS EQUAL TO IXR-KEY INVALID KEY CONTINUE
               END-START.
           CLOSE IXR.
           OPEN INPUT RLR.
           START RLR KEY IS EQUAL TO RLR-KEY INVALID KEY CONTINUE
               END-START.
           CLOSE RLR.
           STOP RUN.
      *>--- test
      *> id: l1_open_no_first_record
      *> rules: [GR-14.9.27.4-9]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.27.4 GR9 — "Execution of the OPEN statement does not
      *> obtain or release the first record."
      *> Two observable halves, one per verb of the rule.
      *> OBTAIN. FA holds REC001, REC002. If the OPEN had obtained the
      *> first record, the first READ after it would deliver REC002.
      *> It delivers REC001, and the second READ delivers REC002, so
      *> the OPEN consumed nothing. The third READ is the at end
      *> condition, '10' (§2023:9.1.13.4 GR1a) — the file really held two
      *> records, not three.
      *> RELEASE, on an EMPTY file. FB is opened OUTPUT and closed with
      *> no WRITE between. §2023:14.9.27.4 GR18: "After the creation of the
      *> file, the file contains no records" — the OPEN released none
      *> from the record area — so the first READ after re-opening it
      *> is immediately at end, '10'.
      *> RELEASE, on a NON-empty file. FA is opened EXTEND and closed
      *> with no WRITE between. Had that OPEN released a record, FA
      *> would now hold three; it still holds exactly REC001, REC002
      *> and then at end.
      *> Every OPEN below is on an available file or creates one, so
      *> each reports '00' (Table 18 + §2023:9.1.13.2 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OPN09.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "l1opn09a.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT FB ASSIGN TO "l1opn09b.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-B.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 A-REC PIC X(6).
       FD FB.
       01 B-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01 ST-A PIC XX.
       01 ST-B PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT FA
           MOVE "REC001" TO A-REC
           WRITE A-REC
           MOVE "REC002" TO A-REC
           WRITE A-REC
           CLOSE FA
      *> GR9, "obtain".
           OPEN INPUT FA
           DISPLAY "OPEN=" ST-A
           READ FA AT END CONTINUE END-READ
           DISPLAY "FIRST=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "SECOND=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "AFTER=" ST-A
           CLOSE FA
      *> GR9, "release", on an empty file.
           OPEN OUTPUT FB
           DISPLAY "BOPEN=" ST-B
           CLOSE FB
           OPEN INPUT FB
           DISPLAY "BIN=" ST-B
           READ FB AT END CONTINUE END-READ
           DISPLAY "BREAD=" ST-B
           CLOSE FB
      *> GR9, "release", on a non-empty file.
           OPEN EXTEND FA
           DISPLAY "EXT=" ST-A
           CLOSE FA
           OPEN INPUT FA
           READ FA AT END CONTINUE END-READ
           DISPLAY "E1=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "E2=" A-REC
           READ FA AT END CONTINUE END-READ
           DISPLAY "E3=" ST-A
           CLOSE FA
           EXIT PROGRAM.
       END PROGRAM L1OPN09.
      *>--- test
      *> id: pb318-open-report-file-input
      *> rules: [SR-14.9.27.3-1]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 14.9.27.3 SR1 - "The OPEN statement for a report file shall not contain the INPUT
      *> phrase or the I-O phrase." 13.18.46.3 SR3 says the same from the file's side: the subject of an
      *> FD carrying a REPORT clause may be referenced in the procedure division only by USE, the WHEN
      *> phrase of a PERFORM, CLOSE, or the OPEN statement with the OUTPUT or EXTEND phrase. Both the
      *> INPUT and the I-O open below compiled clean until kb/Work PB318.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB318RPI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb318rpi.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS RP1.
       REPORT SECTION.
       RD RP1.
       01 TYPE IS DETAIL.
          05 LINE PLUS 1 COLUMN 1 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RPTF
           CLOSE RPTF
           OPEN I-O RPTF
           CLOSE RPTF
           STOP RUN.
      *>--- test
      *> id: pb6488-s2-open-report-2002
      *> rules: [SR-14.9.27.3-1]
      *> portable: unverified
      *>---
      *> PB6488 S2: the 2002 counterpart of pb318-open-report-file-input, the same program. At --std 2002 the message cites this
      *> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
      *> ISO 1989:2023 14.9.27.3 SR1 - "The OPEN statement for a report file shall not contain the INPUT
      *> phrase or the I-O phrase." 13.18.46.3 SR3 says the same from the file's side: the subject of an
      *> FD carrying a REPORT clause may be referenced in the procedure division only by USE, the WHEN
      *> phrase of a PERFORM, CLOSE, or the OPEN statement with the OUTPUT or EXTEND phrase. Both the
      *> INPUT and the I-O open below compiled clean until kb/Work PB318.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2OPENREPORT2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPTF ASSIGN TO "pb318rpi.txt".
       DATA DIVISION.
       FILE SECTION.
       FD RPTF REPORT IS RP1.
       REPORT SECTION.
       RD RP1.
       01 TYPE IS DETAIL.
          05 LINE PLUS 1 COLUMN 1 PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN.
           OPEN INPUT RPTF
           CLOSE RPTF
           OPEN I-O RPTF
           CLOSE RPTF
           STOP RUN.
