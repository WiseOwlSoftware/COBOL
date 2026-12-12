      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5159-rewrite-record-word-at-85
      *> rules: [FMT-14.9.35.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5159 - the edition half of pb5159_rewrite_record_word_2002. §1985:VII.4.5.2 prints
      *> REWRITE record-name-1 [FROM identifier-1] with no word RECORD. Expected: COBOL0900 at 85, at RECORD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5159NRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5159NRW"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "NEW01".
       PROCEDURE DIVISION.
       P1.
           OPEN I-O F.
           REWRITE R RECORD FROM W.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: pb5159_rewrite_record_word_2002
      *> rules: [FMT-14.9.35.2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5159 - the optional word RECORD after REWRITE's record-name. §2023:14.9.35.2 prints
      *> REWRITE {record-name-1 | FILE file-name-1} RECORD [FROM ...], RECORD not underlined (the ISO/IEC 1989:2002
      *> format 14.8.33.1 prints the same). The record OLD01 is read back, rewritten from W ("NEW01") and read again:
      *> NEW01.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5159RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5159RW"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(5).
       WORKING-STORAGE SECTION.
       01  W PIC X(5) VALUE "NEW01".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "OLD01" TO R.
           WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "EOF" END-READ.
           REWRITE R RECORD FROM W.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF" END-READ.
           DISPLAY R.
           CLOSE F.
           GOBACK.
       END PROGRAM PB5159RW.
      *>--- test
      *> id: pb5579-rewrite-file-at-85
      *> rules: [FMT-14.9.35.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5579 - the edition half of pb5579_rewrite_file. §1985:VII.4.5.2 prints REWRITE record-name-1 [FROM
      *> identifier-1] with no FILE alternative; the 2002 format (14.8.33.1) adds it. Expected: COBOL0900 at 85, at FILE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5579N02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P5579N02.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R PIC X(10).
       WORKING-STORAGE SECTION.
       01 W10 PIC X(10) VALUE "EXACT-TEN!".
       PROCEDURE DIVISION.
       MAIN.
           OPEN I-O F.
           REWRITE FILE F FROM W10.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: l1m8_rewrite_format_85
      *> rules: [FMT-14.9.35.2, 1985-GR-VII.4.5.4-9, 1985-GR-VIII.4.6.4-11, 1985-GR-IX.4.6.4-11]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.35.2 REWRITE general format — the phrases a COBOL-85
      *> program can write: FROM identifier-1, INVALID KEY, NOT INVALID
      *> KEY, END-REWRITE (retry-phrase, the LOCK phrases, FROM literal-1
      *> and the FILE arm are later additions; they are pinned at 2023 by
      *> conformance:cases/14.7.9-RETRY/l1m8_rewrite_format_phrases)
      *> Format (2023 text): REWRITE {record-name-1 | FILE file-name-1}
      *>   [RECORD] [FROM {identifier-1 | literal-1}] [retry-phrase]
      *>   [WITH LOCK | WITH NO LOCK]
      *>   [ |INVALID KEY imperative-1| |NOT INVALID KEY imperative-2| ]
      *>   [END-REWRITE]
      *>   cite.py --check 14.9.35.2 "retry-phrase is described in
      *>     14.7.9" -> OK §2023:14.9.35.2 (General format)
      *> The 1985 text is not in the repository, so this program writes
      *> the key phrases only in INVALID-then-NOT order (legal under the
      *> 2023 choice indicators, §2023:5.2.6.4, and in the classic order).
      *> Semantics (INDEXED, ACCESS DYNAMIC, keys K1..K4):
      *>   FROM identifier-1 = "MOVE identifier-1 TO record-name-1"
      *>     then the REWRITE without FROM (OK §2023:14.9.35.4 GR7).
      *>   No record with the prime key -> '23' (OK §2023:14.9.35.4 GR23).
      *>   INVALID KEY / NOT INVALID KEY branches (OK §2023:9.1.14 2)).
      *>   '00' = successful completion (OK §2023:9.1.13.2 GR1).
      *> Legs:
      *>   E1 FROM identifier, INVALID KEY + NOT INVALID KEY,
      *>      END-REWRITE, K1 present                     -> 00 N
      *>   E2 bare REWRITE record-name, K2 present         -> 00 -
      *>   E3 INVALID KEY alone, K9 absent                 -> 23 I
      *>   E4 NOT INVALID KEY alone, K3 present            -> 00 N
      *> Read-back in key order: K1..K3 rewritten, K4 untouched, no K9.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1M8R85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "l1m8r85.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               FILE STATUS IS F-ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC.
          05 F-KEY PIC XX.
          05 F-DAT PIC X(8).
       WORKING-STORAGE SECTION.
       01 F-ST   PIC XX.
       01 W-BR   PIC X.
       01 W-SRC  PIC X(10) VALUE "K1IDENT-01".
       01 W-EOF  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "K1ORIGINAL" TO F-REC. WRITE F-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "K2ORIGINAL" TO F-REC. WRITE F-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "K3ORIGINAL" TO F-REC. WRITE F-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "K4ORIGINAL" TO F-REC. WRITE F-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE F.
           OPEN I-O F.
           MOVE "-" TO W-BR.
           REWRITE F-REC FROM W-SRC
               INVALID KEY MOVE "I" TO W-BR
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "E1 " F-ST " " W-BR.
           MOVE "-" TO W-BR.
           MOVE "K2BARE-002" TO F-REC.
           REWRITE F-REC INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "E2 " F-ST " " W-BR.
           MOVE "K9NOSUCH-9" TO F-REC.
           REWRITE F-REC
               INVALID KEY MOVE "I" TO W-BR
           END-REWRITE.
           DISPLAY "E3 " F-ST " " W-BR.
           MOVE "-" TO W-BR.
           MOVE "K3NOTIK-03" TO F-REC.
           REWRITE F-REC
               INVALID KEY CONTINUE
               NOT INVALID KEY MOVE "N" TO W-BR
           END-REWRITE.
           DISPLAY "E4 " F-ST " " W-BR.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL W-EOF = 1
               READ F NEXT RECORD
                   AT END MOVE 1 TO W-EOF
                   NOT AT END DISPLAY "B=" F-REC
               END-READ
           END-PERFORM.
           CLOSE F.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM L1M8R85.
      *>--- test
      *> id: pb6070_rewrite_record_relative_past_description
      *> rules: [GR-13.18.43.4-2, GR-14.9.33.4-2, GR-14.9.35.4-16, GR-14.9.35.4-18, GR-14.9.35.4-20]
      *> accept: [2023]
      *>---
      *> REWRITE of a record sequential and a relative record that the READ
      *> delivered whole past the one record description: RECORD IS VARYING 1
      *> TO 120 over a PIC X(110) record (legal, §2023:13.18.43.3 SR4). Positions
      *> 111 to 120 of the record area (§2023:13.18.43.4 GR2: the RECORD clause
      *> "specifies the size of records in the record area") hold what the READ
      *> delivered, so a REWRITE at DR=120 writes them back as read, never spaces.
      *> Each file holds two 120-byte records: A x119 Z and B x119 Y.
      *> SEQUENTIAL. rec 1: X into column 1, REWRITE at DR=120: '00'.
      *>   rec 2: DR=115, not the size of the record replaced:
      *>   §2023:14.9.35.4 GR16 '44', the record unchanged.
      *> RELATIVE. rec 1: as above, '00'. rec 2: DR=121, above integer-3:
      *>   §2023:14.9.35.4 GR20 '44', the record unchanged. (GR18: a relative
      *>   record's size may differ, so the length itself is no refusal.)
      *> Read back: X A..A Z (columns 1, 110, 111, 120) and B..B Y.
      *> Each '44' runs the USE procedure (§2023:14.9.49.4), which displays the
      *>   status and resumes at the next statement (§2023:14.9.33.4 GR2).
      *> EXPECTED OUTPUT, derived from those rules: the lines below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "PB6070S.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SR ASSIGN TO "PB6070S.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT RW ASSIGN TO "PB6070T.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL.
           SELECT RR ASSIGN TO "PB6070T.DAT"
               ORGANIZATION IS RELATIVE ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD SW RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DW.
       01 SWR PIC X(120).
       FD SR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 SRR PIC X(110).
       FD RW RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DW.
       01 RWR PIC X(120).
       FD RR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 RRR PIC X(110).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 DW PIC 999 VALUE 120.
       01 W PIC X(120).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SR RR.
       D-IO-P.
           DISPLAY "USE FS=" FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT SW RW.
           MOVE ALL "A" TO SWR.
           MOVE "Z" TO SWR(120:1).
           WRITE SWR.
           MOVE SWR TO RWR.
           WRITE RWR.
           MOVE ALL "B" TO SWR.
           MOVE "Y" TO SWR(120:1).
           WRITE SWR.
           MOVE SWR TO RWR.
           WRITE RWR.
           CLOSE SW RW.
           OPEN I-O SR.
           READ SR.
           MOVE DR TO DRE
           DISPLAY "SEQ READ1 FS=" FS " DR=" DRE.
           MOVE "X" TO SRR(1:1).
           REWRITE SRR.
           DISPLAY "SEQ REWRITE1 FS=" FS.
           READ SR.
           MOVE DR TO DRE
           DISPLAY "SEQ READ2 FS=" FS " DR=" DRE.
           MOVE "X" TO SRR(1:1).
           MOVE 115 TO DR.
           REWRITE SRR.
           DISPLAY "SEQ REWRITE2 FS=" FS.
           CLOSE SR.
           OPEN I-O RR.
           READ RR.
           MOVE DR TO DRE
           DISPLAY "REL READ1 FS=" FS " DR=" DRE.
           MOVE "X" TO RRR(1:1).
           REWRITE RRR.
           DISPLAY "REL REWRITE1 FS=" FS.
           READ RR.
           MOVE DR TO DRE
           DISPLAY "REL READ2 FS=" FS " DR=" DRE.
           MOVE "X" TO RRR(1:1).
           MOVE 121 TO DR.
           REWRITE RRR.
           DISPLAY "REL REWRITE2 FS=" FS.
           CLOSE RR.
           OPEN INPUT SR RR.
           PERFORM 2 TIMES
               MOVE ALL "*" TO W
               READ SR INTO W
               MOVE DR TO DRE
               DISPLAY "SEQ FS=" FS " DR=" DRE " [" W(1:1) "|" W(110:2)
                   "|" W(120:1) "]"
           END-PERFORM.
           PERFORM 2 TIMES
               MOVE ALL "*" TO W
               READ RR INTO W
               MOVE DR TO DRE
               DISPLAY "REL FS=" FS " DR=" DRE " [" W(1:1) "|" W(110:2)
                   "|" W(120:1) "]"
           END-PERFORM.
           CLOSE SR RR.
           GOBACK.
       END PROGRAM PB6070S.
      *>--- test
      *> id: pb6070_rewrite_line_sequential_past_description
      *> rules: [GR-13.18.43.4-2, GR-14.9.33.4-2, GR-14.9.35.4-17]
      *> accept: [2023]
      *>---
      *> REWRITE of a LINE SEQUENTIAL record that the READ delivered whole past its
      *> one record description: RECORD IS VARYING 1 TO 120 over a PIC X(80)
      *> record (legal, §2023:13.18.43.3 SR4), so a 100-column line is one record
      *> of the file (§2023:13.18.43.4 GR7) and positions 81 to 100 of the record
      *> area (§2023:13.18.43.4 GR2: the RECORD clause "specifies the size of
      *> records in the record area") hold what the READ delivered.
      *> Three 100-column lines: A..A Z, B..B Y, C x80 D x10 E x9 F.
      *> rec 1: DR=100 (as read). REWRITE R80 after X into column 1: '00', and
      *>   columns 81-100 are written back as read (A..A Z), never spaces.
      *> rec 2: DR=110, more bytes than the record replaced:
      *>   §2023:14.9.35.4 GR17b '44', the line unchanged.
      *> rec 3: DR=90, fewer bytes: §2023:14.9.35.4 GR17c, the record is
      *>   space filled to the replaced record's 100 and replaces it, '00':
      *>   X, C x79, the D x10 of
      *>   columns 81-90 as read, then spaces in 91-100.
      *> Read back: each line whole (FS=00 DR=100).
      *> Each '44' runs the USE procedure (§2023:14.9.49.4), which displays the
      *>   status and resumes at the next statement (§2023:14.9.33.4 GR2).
      *> EXPECTED OUTPUT, derived from those rules: the lines below.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6070R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "PB6070R.DAT"
               ORGANIZATION IS LINE SEQUENTIAL.
           SELECT FR ASSIGN TO "PB6070R.DAT"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD FW.
       01 RW PIC X(100).
       FD FR RECORD IS VARYING IN SIZE FROM 1 TO 120
             DEPENDING ON DR.
       01 R80 PIC X(80).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 DR PIC 999.
       01 DRE PIC ZZ9.
       01 W PIC X(120).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FR.
       D-IO-P.
           DISPLAY "USE FS=" FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT FW.
           MOVE ALL "A" TO RW.
           MOVE "Z" TO RW(100:1).
           WRITE RW.
           MOVE ALL "B" TO RW.
           MOVE "Y" TO RW(100:1).
           WRITE RW.
           MOVE ALL "C" TO RW.
           MOVE ALL "D" TO RW(81:10).
           MOVE ALL "E" TO RW(91:9).
           MOVE "F" TO RW(100:1).
           WRITE RW.
           CLOSE FW.
           OPEN I-O FR.
           READ FR.
           MOVE DR TO DRE
           DISPLAY "READ1 FS=" FS " DR=" DRE.
           MOVE "X" TO R80(1:1).
           REWRITE R80.
           DISPLAY "REWRITE1 FS=" FS.
           READ FR.
           MOVE DR TO DRE
           DISPLAY "READ2 FS=" FS " DR=" DRE.
           MOVE "X" TO R80(1:1).
           MOVE 110 TO DR.
           REWRITE R80.
           DISPLAY "REWRITE2 FS=" FS.
           READ FR.
           MOVE DR TO DRE
           DISPLAY "READ3 FS=" FS " DR=" DRE.
           MOVE "X" TO R80(1:1).
           MOVE 90 TO DR.
           REWRITE R80.
           DISPLAY "REWRITE3 FS=" FS.
           CLOSE FR.
           OPEN INPUT FR.
           PERFORM 3 TIMES
               MOVE ALL "*" TO W
               READ FR INTO W
               MOVE DR TO DRE
               DISPLAY "FS=" FS " DR=" DRE " [" W(1:2) "|" W(80:2)
                   "|" W(90:2) "|" W(99:2) "]"
           END-PERFORM.
           CLOSE FR.
           GOBACK.
       END PROGRAM PB6070R.
      *>--- test
      *> id: l1c25_rewrite_from_item_available
      *> rules: [GR-14.9.35.4-10]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.35.4 GR10 — after REWRITE ... FROM identifier-1 the
      *> content of identifier-1 (not in the rewrite file's records) is
      *> still available.
      *> "After the execution of the REWRITE statement is complete, the
      *> information in the area referenced by identifier-1 is
      *> available, provided that identifier-1 is not one or part of
      *> one of the record descriptions subordinate to the
      *> file-description, even though the information in the area
      *> referenced by record-name-1 is not available except as
      *> specified for the SAME RECORD AREA clause as indicated in
      *> General rule 6."
      *> cite.py: OK  §2023:14.9.35.4 GR10  (General rules)
      *> cite.py: OK  §2023:14.9.35.4 GR7  (General rules) - FROM = MOVE
      *>   identifier-1 TO record-name-1, then REWRITE without FROM
      *> cite.py: OK  §2023:14.9.25.4 GR6  (General rules) - a) alphanumeric
      *>   receiver: truncation/space filling per 14.6.8
      *> identifier-1 items are in WORKING-STORAGE. Senders are chosen
      *> so the implicit MOVE changes the image (longer, numeric), so an
      *> implementation that wrote the record image back into
      *> identifier-1 would show it.
      *> Derivation (each line):
      *>  F1 W-LONG X(12) "YYYYYYYYYYYZ" into the X(10) record 1 -> 00;
      *>     W-LONG still "YYYYYYYYYYYZ" (GR10); the record holds the
      *>     first 10 characters "YYYYYYYYYY" (MOVE truncation).
      *>  F2 W-NUM 9(4) 1234 into record 2 -> 00; W-NUM still 1234;
      *>     record "1234" + 6 spaces.
      *>  F3 W-LONG into record 9 (absent) -> 23; "complete" covers an
      *>     unsuccessful execution too: W-LONG still "YYYYYYYYYYYZ".
      *>  Read-back: [YYYYYYYYYY] [1234      ].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-FILE ASSIGN TO "L1C25F.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-KEY
               FILE STATUS IS R-ST.
       DATA DIVISION.
       FILE SECTION.
       FD R-FILE.
       01 R-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01 R-ST   PIC XX.
       01 R-KEY  PIC 9(4).
       01 W-LONG PIC X(12) VALUE "YYYYYYYYYYYZ".
       01 W-NUM  PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R-FILE.
           MOVE 1 TO R-KEY. MOVE "AAAAAAAAAA" TO R-REC. WRITE R-REC.
           MOVE 2 TO R-KEY. MOVE "BBBBBBBBBB" TO R-REC. WRITE R-REC.
           CLOSE R-FILE.
           OPEN I-O R-FILE.
           MOVE 1 TO R-KEY.
           REWRITE R-REC FROM W-LONG.
           DISPLAY "F1 ST=" R-ST " W=" W-LONG.
           MOVE 2 TO R-KEY.
           REWRITE R-REC FROM W-NUM.
           DISPLAY "F2 ST=" R-ST " W=" W-NUM.
           MOVE 9 TO R-KEY.
           REWRITE R-REC FROM W-LONG
               INVALID KEY CONTINUE
           END-REWRITE.
           DISPLAY "F3 ST=" R-ST " W=" W-LONG.
           MOVE 1 TO R-KEY. READ R-FILE.
           DISPLAY "[" R-REC "]".
           MOVE 2 TO R-KEY. READ R-FILE.
           DISPLAY "[" R-REC "]".
           CLOSE R-FILE.
           GOBACK.
       END PROGRAM L1C25F.
      *>--- test
      *> id: l1c25_rewrite_record_lock_release
      *> rules: [GR-14.9.35.4-12]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.35.4 GR12 — REWRITE record-lock release/set rules
      *> (single locking a) 1. and a) 2., multiple locking b), c)).
      *> "12) If record locks are in effect, the following actions take
      *> place at the beginning or at the successful completion of the
      *> execution of the REWRITE statement:
      *>  a) If single record locking is specified for the rewrite file
      *>  connector: 1. If that file connector holds a record lock on
      *>  the record to be logically replaced, that lock is released at
      *>  completion unless the WITH LOCK phrase is specified.
      *>  2. If that
      *>  file connector holds a record lock on a record other than the
      *>  one to be logically replaced, that lock is released at the
      *>  beginning.
      *>  b) If multiple record locking is specified for the rewrite
      *>  file connector, and a record lock is associated with the
      *>  record to be logically replaced, that record lock is released
      *>  at completion only when the WITH NO LOCK phrase is specified
      *>  and the record to be logically replaced was already locked by
      *>  that file connector.
      *>  c) If the WITH LOCK phrase is specified, the record lock
      *>  associated with the record to be replaced is set at
      *>  completion."
      *> cite.py: OK  §2023:14.9.35.4 GR12  (General rules) - lead-in, a) 1.,
      *>   a) 2., b) and c) each checked separately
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
      *> cite.py: OK  §2023:9.1.16   (Record locking) - "all record locks
      *>   established for a file are released by the execution of an
      *>   explicit or implicit CLOSE statement for the file."
      *> Probe: observer connector Q (LOCK MODE MANUAL, never locks)
      *> READs a record randomly: 51 = locked by another connector,
      *> 00 = not locked. Every sharing connector states SHARING WITH
      *> ALL OTHER explicitly (no implementor default is relied on).
      *> P = single locking (LOCK MODE MANUAL), M = multiple locking.
      *> Derivation of the expected lines:
      *>  S1: P READ 1 WITH LOCK sets P's lock on 1 -> Q1=51. P REWRITE
      *>      1 (no phrase) -> 00; a) 1. releases it at completion ->
      *>      Q1=00 and Q sees the new content.
      *>  S2: P READ 1 WITH LOCK; P REWRITE 1 WITH LOCK -> a) 1. does
      *>      not release, c) sets the lock -> Q1=51.
      *>  S3: P still locks 1; P REWRITE 2 (no phrase) -> a) 2. releases
      *>      the lock on 1 at the beginning -> Q1=00; MANUAL mode sets
      *>      no lock without a LOCK phrase -> Q2=00.
      *>  S4: P READ 3 WITH LOCK -> Q3=51. P REWRITE 9 (no such slot)
      *>      -> invalid key, 23 (GR21). The lock on 3 is on a record
      *>      other than the one to be replaced, released "at the
      *>      beginning" (a) 2.; also §2023:12.4.5.9.4 GR6: ANY I-O statement
      *>      releases it) -> Q3=00 although the REWRITE failed.
      *>  S5: M READ 1 WITH LOCK, READ 2 WITH LOCK (both kept, GR7).
      *>      M REWRITE 1 (no phrase) -> b): released only with WITH NO
      *>      LOCK -> Q1=51; nothing releases the lock on 2 -> Q2=51.
      *>  S6: M REWRITE 2 WITH NO LOCK -> b) releases it -> Q2=00;
      *>      the lock on 1 stays -> Q1=51.
      *>  S7: M REWRITE 3 WITH LOCK (3 not locked before) -> c) sets it
      *>      -> Q3=51.
      *>  S8: CLOSE M releases all its locks (§2023:9.1.16) -> Q1=00, Q3=00.
      *>  Final contents: 1 = M's rewrite, 2 = M's, 3 = M's, 4 intact.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25G.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "L1C25G.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS S-ST
               SHARING WITH NO OTHER.
           SELECT P-FILE ASSIGN TO "L1C25G.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS P-KEY
               FILE STATUS IS P-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL.
           SELECT M-FILE ASSIGN TO "L1C25G.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS M-KEY
               FILE STATUS IS M-ST
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL WITH LOCK ON MULTIPLE RECORDS.
           SELECT Q-FILE ASSIGN TO "L1C25G.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS Q-KEY
               FILE STATUS IS Q-ST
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
       WORKING-STORAGE SECTION.
       01 S-ST  PIC XX.
       01 P-ST  PIC XX.
       01 M-ST  PIC XX.
       01 Q-ST  PIC XX.
       01 P-KEY PIC 9(4).
       01 M-KEY PIC 9(4).
       01 Q-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S-FILE.
           MOVE "AAAAAAAAAA" TO S-REC. WRITE S-REC.
           MOVE "BBBBBBBBBB" TO S-REC. WRITE S-REC.
           MOVE "CCCCCCCCCC" TO S-REC. WRITE S-REC.
           MOVE "DDDDDDDDDD" TO S-REC. WRITE S-REC.
           CLOSE S-FILE.
           OPEN I-O P-FILE.
           OPEN INPUT Q-FILE.
           DISPLAY "OPEN P=" P-ST " Q=" Q-ST.
      *> S1: single locking, no phrase: released at completion.
           MOVE 1 TO P-KEY.
           READ P-FILE WITH LOCK.
           DISPLAY "S1 READ=" P-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S1 Q1=" Q-ST.
           REWRITE P-REC FROM "P1-REWRITE".
           DISPLAY "S1 REW=" P-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S1 Q1=" Q-ST " " Q-REC.
      *> S2: single locking, WITH LOCK: kept.
           MOVE 1 TO P-KEY.
           READ P-FILE WITH LOCK.
           REWRITE P-REC FROM "P1-LOCKED " WITH LOCK.
           DISPLAY "S2 REW=" P-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S2 Q1=" Q-ST.
      *> S3: single locking, lock on another record released.
           MOVE 2 TO P-KEY.
           REWRITE P-REC FROM "P2-REWRITE".
           DISPLAY "S3 REW=" P-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S3 Q1=" Q-ST " " Q-REC.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S3 Q2=" Q-ST " " Q-REC.
      *> S4: released at the beginning even when the REWRITE fails.
           MOVE 3 TO P-KEY.
           READ P-FILE WITH LOCK.
           MOVE 3 TO Q-KEY. READ Q-FILE.
           DISPLAY "S4 Q3=" Q-ST.
           MOVE 9 TO P-KEY.
           REWRITE P-REC FROM "P9-REWRITE"
               INVALID KEY DISPLAY "S4 INVALID KEY"
           END-REWRITE.
           DISPLAY "S4 REW=" P-ST.
           MOVE 3 TO Q-KEY. READ Q-FILE.
           DISPLAY "S4 Q3=" Q-ST " " Q-REC.
           CLOSE P-FILE.
      *> S5: multiple locking, no phrase: kept.
           OPEN I-O M-FILE.
           MOVE 1 TO M-KEY. READ M-FILE WITH LOCK.
           DISPLAY "S5 READ1=" M-ST.
           MOVE 2 TO M-KEY. READ M-FILE WITH LOCK.
           DISPLAY "S5 READ2=" M-ST.
           MOVE 1 TO M-KEY.
           REWRITE M-REC FROM "M1-REWRITE".
           DISPLAY "S5 REW=" M-ST.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S5 Q1=" Q-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S5 Q2=" Q-ST.
      *> S6: multiple locking, WITH NO LOCK: released.
           MOVE 2 TO M-KEY.
           REWRITE M-REC FROM "M2-NOLOCK " WITH NO LOCK.
           DISPLAY "S6 REW=" M-ST.
           MOVE 2 TO Q-KEY. READ Q-FILE.
           DISPLAY "S6 Q2=" Q-ST " " Q-REC.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S6 Q1=" Q-ST.
      *> S7: WITH LOCK sets a lock on a record not locked before.
           MOVE 3 TO M-KEY.
           REWRITE M-REC FROM "M3-LOCKED " WITH LOCK.
           DISPLAY "S7 REW=" M-ST.
           MOVE 3 TO Q-KEY. READ Q-FILE.
           DISPLAY "S7 Q3=" Q-ST.
      *> S8: CLOSE releases every lock.
           CLOSE M-FILE.
           MOVE 1 TO Q-KEY. READ Q-FILE.
           DISPLAY "S8 Q1=" Q-ST " " Q-REC.
           MOVE 3 TO Q-KEY. READ Q-FILE.
           DISPLAY "S8 Q3=" Q-ST " " Q-REC.
           MOVE 4 TO Q-KEY. READ Q-FILE.
           DISPLAY "S8 Q4=" Q-ST " " Q-REC.
           CLOSE Q-FILE.
           GOBACK.
       END PROGRAM L1C25G.
      *>--- test
      *> id: l1c25_rewrite_position_unaffected
      *> rules: [GR-14.9.35.4-13]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.35.4 GR13 — REWRITE leaves the file position
      *> indicator where the preceding READ set it (sequential file;
      *> relative file in sequential and dynamic access).
      *> "The file position indicator in the rewrite file connector is
      *> not affected by the execution of a REWRITE statement."
      *> cite.py: OK  §2023:14.9.35.4 GR13  (General rules)
      *> cite.py: OK  §2023:14.9.35.4 GR5  (General rules) - sequential
      *>   access: the REWRITE replaces the record accessed by the READ
      *> cite.py: OK  §2023:14.9.30.4 GR21  (General rules) - c) "If the file
      *>   position indicator was established by a prior successful
      *>   READ statement, the first existing record in the physical
      *>   file whose relative key number is greater than the file
      *>   position indicator if NEXT is specified or implied" (the
      *>   relative-file and sequential-file lists state it alike);
      *>   f) the READ sets the file position indicator to the
      *>   (relative) record number of the record made available.
      *> So a following READ NEXT delivers the record after the one the
      *> last READ delivered, however the REWRITE was targeted; a
      *> REWRITE that moved the indicator to its own target would skip
      *> or repeat records.
      *> Four records AAAAA..DDDDD in each file.
      *> Derivation (each line):
      *>  SEQ: READ -> AAAAA, READ -> BBBBB (FPI=2); REWRITE 2 -> 00;
      *>       READ -> record 3: "SEQ ST=00 NEXT=CCCCC".
      *>  RSQ: relative, sequential access, same steps:
      *>       "RSQ ST=00 NEXT=CCCCC".
      *>  RDY: relative, dynamic access: READ key 1 (FPI=1); REWRITE
      *>       key 3 by RELATIVE KEY (random form) -> 00; READ NEXT ->
      *>       first record with number > 1 = record 2:
      *>       "RDY ST=00 NEXT=BBBBB". Record 3 now holds "33333".
      *>  Read-back: "SEQ2=22222", "RSQ2=22222", "RDY3=33333".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S-FILE ASSIGN TO "L1C25C1.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS S-ST.
           SELECT Q-FILE ASSIGN TO "L1C25C2.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS Q-ST.
           SELECT D-FILE ASSIGN TO "L1C25C3.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS D-KEY
               FILE STATUS IS D-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S-FILE.
       01 S-REC PIC X(5).
       FD Q-FILE.
       01 Q-REC PIC X(5).
       FD D-FILE.
       01 D-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 S-ST  PIC XX.
       01 Q-ST  PIC XX.
       01 D-ST  PIC XX.
       01 D-KEY PIC 9(4).
       01 W-ST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT S-FILE Q-FILE D-FILE.
           MOVE "AAAAA" TO S-REC Q-REC D-REC.
           MOVE 1 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "BBBBB" TO S-REC Q-REC D-REC.
           MOVE 2 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "CCCCC" TO S-REC Q-REC D-REC.
           MOVE 3 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE "DDDDD" TO S-REC Q-REC D-REC.
           MOVE 4 TO D-KEY.
           WRITE S-REC. WRITE Q-REC INVALID KEY CONTINUE END-WRITE
           . WRITE D-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE S-FILE Q-FILE D-FILE.
      *> Sequential organization.
           OPEN I-O S-FILE.
           READ S-FILE AT END CONTINUE END-READ
           . READ S-FILE AT END CONTINUE END-READ
           .
           MOVE "22222" TO S-REC.
           REWRITE S-REC.
           MOVE S-ST TO W-ST.
           READ S-FILE AT END CONTINUE END-READ
           .
           DISPLAY "SEQ ST=" W-ST " NEXT=" S-REC.
           CLOSE S-FILE.
      *> Relative organization, sequential access.
           OPEN I-O Q-FILE.
           READ Q-FILE AT END CONTINUE END-READ
           . READ Q-FILE AT END CONTINUE END-READ
           .
           MOVE "22222" TO Q-REC.
           REWRITE Q-REC.
           MOVE Q-ST TO W-ST.
           READ Q-FILE AT END CONTINUE END-READ
           .
           DISPLAY "RSQ ST=" W-ST " NEXT=" Q-REC.
           CLOSE Q-FILE.
      *> Relative organization, dynamic access.
           OPEN I-O D-FILE.
           MOVE 1 TO D-KEY.
           READ D-FILE INVALID KEY CONTINUE END-READ
           .
           MOVE 3 TO D-KEY.
           MOVE "33333" TO D-REC.
           REWRITE D-REC INVALID KEY CONTINUE END-REWRITE
           .
           MOVE D-ST TO W-ST.
           READ D-FILE NEXT RECORD AT END CONTINUE END-READ
           .
           DISPLAY "RDY ST=" W-ST " NEXT=" D-REC.
           CLOSE D-FILE.
      *> Read-back.
           OPEN INPUT S-FILE Q-FILE D-FILE.
           READ S-FILE AT END CONTINUE END-READ
           . READ S-FILE AT END CONTINUE END-READ
           .
           DISPLAY "SEQ2=" S-REC.
           READ Q-FILE AT END CONTINUE END-READ
           . READ Q-FILE AT END CONTINUE END-READ
           .
           DISPLAY "RSQ2=" Q-REC.
           MOVE 3 TO D-KEY.
           READ D-FILE INVALID KEY CONTINUE END-READ
           .
           DISPLAY "RDY3=" D-REC.
           CLOSE S-FILE Q-FILE D-FILE.
           EXIT PROGRAM.
       END PROGRAM L1C25C.
      *>--- test
      *> id: pb1907_keyed_rewrite_past_record
      *> rules: [GR-14.9.35.4-15, GR-14.9.51.4-13]
      *> accept: [85, 2002]
      *>---
      *> kb/Work PB1907 - ISO 14.9.51.4 GR13 and 14.9.35.4 GR15 (Annex A.2
      *> items 64 and 49): when the number of bytes to be written is greater
      *> than the number of bytes in record-name-1, "the content of the bytes
      *> that extend outside the end of record-name-1 are undefined". This is
      *> the RELATIVE, INDEXED and REWRITE half of the determination that
      *> pb1907_write_past_record pins for WRITE on a sequential file
      *> (docs/CONFORMANCE.md 3, D-WRT1): a byte past record-name-1 is the
      *> record area's content at its position (13.18.33.4 GR3: every level 1
      *> entry under the FD redefines the same area), and a position no record
      *> description occupies is a space. WRITE FROM and REWRITE FROM are the
      *> same case, because GR5 a) / 14.9.35.4 GR7 a) MOVE into record-name-1
      *> first and then run the statement without FROM.
      *>
      *> EXPECTED VALUES (derived from the rule, not from a run):
      *>   R1  RECORD CONTAINS 20 (13.18.43.4 GR6): every record is 20 bytes.
      *>       WRITE RL-SHORT sends ABCDE, then area positions 6-20, which
      *>       RL-LONG filled with Z.
      *>   R2  WRITE FROM: 01234 (GR5 a) MOVE of WS-SRC into the 5-byte
      *>       RL-SHORT), then the Y that RL-LONG held.
      *>   R1' REWRITE of record 1 after the area is refilled: klmno, then X.
      *>   R2' REWRITE FROM: 01234, then the W that RL-LONG held.
      *>   X1  indexed, RECORD CONTAINS 20: KEY and ab are XF-SHORT's five
      *>       bytes; positions 6-20 are the Z that XF-LONG held.
      *>   X1' REWRITE: KEY (the record key, positions 1-3) and the W that
      *>       XF-REST put at positions 4-20 - XF-SHORT covers positions 1-5
      *>       only, and the rest of the record is the area's content.
      *>   V1  RECORD VARYING 5 TO 20 DEPENDING ON: 12 bytes, ABCDE then
      *>       area positions 6-12 (Z). A record sequential REWRITE must be
      *>       the length of the record it replaces (14.9.35.4 GR16): 12.
      *>   V1' REWRITE of those 12 bytes: vwxyz then area positions 6-12 (Q).
      *> COBOL-2002 states the same rules: §2002:14.8.47.3 GR12 (WRITE)
      *> and §2002:14.8.33.3 GR15 (REWRITE), 2002 Annex B.2 items 68, 48.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907KR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL ASSIGN TO "pb1907kr-rel.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS RL-KEY FILE STATUS IS RL-ST.
           SELECT XF ASSIGN TO "pb1907kr-idx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XF-K FILE STATUS IS XF-ST.
           SELECT VF ASSIGN TO "pb1907kr-var.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS VF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RL RECORD CONTAINS 20 CHARACTERS.
       01  RL-SHORT          PIC X(5).
       01  RL-LONG           PIC X(20).
       FD  XF RECORD CONTAINS 20 CHARACTERS.
       01  XF-SHORT.
           05 XF-SK          PIC X(3).
           05 XF-SJ          PIC X(2).
       01  XF-LONG.
           05 XF-K           PIC X(3).
           05 XF-REST        PIC X(17).
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON VF-LEN.
       01  VF-SHORT          PIC X(5).
       01  VF-LONG           PIC X(20).
       WORKING-STORAGE SECTION.
       01  RL-ST             PIC XX.
       01  XF-ST             PIC XX.
       01  VF-ST             PIC XX.
       01  RL-KEY            PIC 9(4).
       01  VF-LEN            PIC 99.
       01  WS-SRC            PIC X(20) VALUE "0123456789ABCDEFGHIJ".
       01  VF-LEN-E PIC Z9.
       PROCEDURE DIVISION.
      *> Relative file: WRITE, WRITE FROM, REWRITE, REWRITE FROM.
       PB4305-LEAD.
           OPEN OUTPUT RL
           MOVE ALL "Z" TO RL-LONG
           MOVE "ABCDE" TO RL-SHORT
           MOVE 1 TO RL-KEY
           WRITE RL-SHORT INVALID KEY CONTINUE END-WRITE
           DISPLAY "R1 WRITE=" RL-ST
           MOVE ALL "Y" TO RL-LONG
           MOVE 2 TO RL-KEY
           WRITE RL-SHORT FROM WS-SRC INVALID KEY CONTINUE END-WRITE
           DISPLAY "R2 WRITE=" RL-ST
           CLOSE RL
           OPEN I-O RL
           MOVE 1 TO RL-KEY
           READ RL INVALID KEY CONTINUE END-READ
           MOVE ALL "X" TO RL-LONG
           MOVE "klmno" TO RL-SHORT
           REWRITE RL-SHORT INVALID KEY CONTINUE END-REWRITE
           DISPLAY "R1 REWRITE=" RL-ST
           MOVE ALL "W" TO RL-LONG
           MOVE 2 TO RL-KEY
           REWRITE RL-SHORT FROM WS-SRC INVALID KEY CONTINUE END-REWRITE
           DISPLAY "R2 REWRITE=" RL-ST
           CLOSE RL
           OPEN INPUT RL
           MOVE 1 TO RL-KEY
           READ RL INVALID KEY CONTINUE END-READ
           DISPLAY "R1 READ=" RL-ST " [" RL-LONG "]"
           MOVE 2 TO RL-KEY
           READ RL INVALID KEY CONTINUE END-READ
           DISPLAY "R2 READ=" RL-ST " [" RL-LONG "]"
           CLOSE RL
      *> Indexed file: WRITE and REWRITE with a key shorter than the record.
           OPEN OUTPUT XF
           MOVE ALL "Z" TO XF-LONG
           MOVE "KEY" TO XF-K
           MOVE "ab" TO XF-SJ
           WRITE XF-SHORT INVALID KEY CONTINUE END-WRITE
           DISPLAY "X1 WRITE=" XF-ST
           CLOSE XF
           OPEN I-O XF
           MOVE "KEY" TO XF-K
           READ XF INVALID KEY CONTINUE END-READ
           DISPLAY "X1 READ=" XF-ST " [" XF-LONG "]"
           MOVE ALL "W" TO XF-REST
           MOVE "KEY" TO XF-K
           REWRITE XF-SHORT INVALID KEY CONTINUE END-REWRITE
           DISPLAY "X1 REWRITE=" XF-ST
           CLOSE XF
           OPEN INPUT XF
           MOVE "KEY" TO XF-K
           READ XF INVALID KEY CONTINUE END-READ
           DISPLAY "X1 READ2=" XF-ST " [" XF-LONG "]"
           CLOSE XF
      *> Record sequential, DEPENDING ON: WRITE, then REWRITE of the record.
           OPEN OUTPUT VF
           MOVE ALL "Z" TO VF-LONG
           MOVE "ABCDE" TO VF-SHORT
           MOVE 12 TO VF-LEN
           WRITE VF-SHORT
           CLOSE VF
           OPEN I-O VF
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 READ=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:VF-LEN) "]"
           MOVE ALL "Q" TO VF-LONG
           MOVE "vwxyz" TO VF-SHORT
           MOVE 12 TO VF-LEN
           REWRITE VF-SHORT
           DISPLAY "V1 REWRITE=" VF-ST
           CLOSE VF
           OPEN INPUT VF
           READ VF AT END CONTINUE END-READ
           MOVE VF-LEN TO VF-LEN-E
           DISPLAY "V1 READ2=" VF-ST " LEN=" VF-LEN-E
                   " [" VF-LONG (1:VF-LEN) "]"
           CLOSE VF
           EXIT PROGRAM.
       END PROGRAM PB1907KR.
      *>--- test
      *> id: pb6966_rewrite_fixed_file_shorter_description_2002
      *> rules: [GR-14.9.35.4-16]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB6966 - a sequential REWRITE through a record
      *> description shorter than integer-1 of a Format 1 RECORD clause.
      *> §1985:VII.3.8.4 GR3 (cite.py: OK): "Integer-1 specifies the
      *> number of character positions contained in each record in the
      *> file", and §1985:II.2.1.4.1 (cite.py: OK): "All input-output
      *> operations on the file can process only this one record size".
      *> So at 85 the record REWRITE B1 releases is 10 positions, equal
      *> to the record replaced, and §1985:VII.4.5.4 GR10's size test
      *> (cite.py: OK) is met.
      *> §2002:14.8.33.3 GR16 (cite.py: OK; §2023:14.9.35.4 GR16 the
      *> same) counts the bytes of "the record referenced by
      *> record-name-1", the description's own size (kb/Work PB1168): a
      *> 7 or 4 byte description is not the 10 bytes replaced, '44'.
      *> Derivation, 85: W1, W2 00 (two 10-position records).  R1 00
      *> reads "AAAA      "; B1 = "XYZ" pads to "XYZ    ", the area
      *> "XYZ       "; RW1 00.  R2 00 reads "BBBBBBB   "; A1 = "QQQQ"
      *> leaves bytes 5-10 "BBB   ": RW2 00, area "QQQQBBB   ".  The
      *> final reads show both rewritten records.
      *> Derivation, 2002 and later: RW1 and RW2 are 44, the updating
      *> operation does not take place, the records read back as written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6966R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB6966R2.DAT"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 10 CHARACTERS.
       01  A1 PIC X(4).
       01  B1 PIC X(7).
       01  C1 PIC X(10).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1
           MOVE "AAAA" TO A1
           WRITE A1
           DISPLAY "W1 " ST
           MOVE "BBBBBBB" TO B1
           WRITE B1
           DISPLAY "W2 " ST
           CLOSE F1
           OPEN I-O F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "R1 " ST
           MOVE "XYZ" TO B1
           REWRITE B1
           DISPLAY "RW1 " ST
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "R2 " ST
           MOVE "QQQQ" TO A1
           REWRITE A1
           DISPLAY "RW2 " ST
           CLOSE F1
           OPEN INPUT F1
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "[" C1 "]"
           READ F1 AT END DISPLAY "EOF" END-READ
           DISPLAY "[" C1 "]"
           CLOSE F1
           GOBACK.
       END PROGRAM PB6966R2.
      *>--- test
      *> id: l1c25_rewrite_length_differs
      *> rules: [GR-14.9.35.4-18, 1985-GR-VIII.4.6.4-3]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.35.4 GR18 — a REWRITE of a relative or indexed file
      *> may replace a record with one of a different length.
      *> "The number of bytes in the record referenced by identifier-1,
      *> the runtime representation of literal-1, or the record
      *> referenced by record-name-1 may differ from the number of
      *> bytes in the record being replaced."
      *> cite.py: OK  §2023:14.9.35.4 GR18  (General rules)
      *> cite.py: OK  §2023:13.18.43.4 GR13a  (General rules) - the REWRITE
      *>   record length is "the content of the data item referenced by
      *>   data-name-1" (DEPENDING ON)
      *> cite.py: OK  §2023:13.18.43.4 GR15  (General rules) - after a
      *>   successful READ data-name-1 holds "the number of bytes in the
      *>   record just read"
      *> Both lengths stay within FROM 5 TO 20, so GR20 ('44') does not
      *> apply; with GR18 the REWRITE succeeds and the new length is
      *> what a later READ reports. (Record sequential files are GR16,
      *> where a length change is unsuccessful; not used here.)
      *> Derivation (each line; LN is zeroed before every READ):
      *>  REL1: record 1 written 10 bytes, rewritten 15 bytes -> 00;
      *>        READ -> LN=  15, "BBBBBBBBBBBBBBB".
      *>  REL2: record 2 written 15 bytes, rewritten 5 bytes -> 00;
      *>        READ -> LN=   5, "DDDDD".
      *>  IDX1: K001 written 10 bytes, rewritten 18 -> 00; READ ->
      *>        LN=  18, "K001EEEEEEEEEEEEEE".
      *>  IDX2: K002 written 16 bytes, rewritten 6 -> 00; READ ->
      *>        LN=   6, "K002FF".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C25E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R-FILE ASSIGN TO "L1C25E1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS R-KEY
               FILE STATUS IS R-ST.
           SELECT X-FILE ASSIGN TO "L1C25E2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS X-KEY
               FILE STATUS IS X-ST.
       DATA DIVISION.
       FILE SECTION.
       FD R-FILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON R-LN.
       01 R-REC PIC X(20).
       FD X-FILE
           RECORD IS VARYING IN SIZE FROM 5 TO 20 CHARACTERS
               DEPENDING ON X-LN.
       01 X-REC.
          05 X-KEY  PIC X(4).
          05 X-DATA PIC X(16).
       WORKING-STORAGE SECTION.
       01 R-ST  PIC XX.
       01 X-ST  PIC XX.
       01 R-KEY PIC 9(4).
       01 R-LN  PIC 9(4).
       01 X-LN  PIC 9(4).
       01  R-LN-E PIC ZZZ9.
       01  X-LN-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R-FILE X-FILE.
           MOVE 1 TO R-KEY. MOVE 10 TO R-LN.
           MOVE ALL "A" TO R-REC. WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE 2 TO R-KEY. MOVE 15 TO R-LN.
           MOVE ALL "C" TO R-REC. WRITE R-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE 10 TO X-LN. MOVE "K001" TO X-KEY.
           MOVE ALL "A" TO X-DATA. WRITE X-REC
               INVALID KEY CONTINUE END-WRITE
           .
           MOVE 16 TO X-LN. MOVE "K002" TO X-KEY.
           MOVE ALL "C" TO X-DATA. WRITE X-REC
               INVALID KEY CONTINUE END-WRITE
           .
           CLOSE R-FILE X-FILE.
           OPEN I-O R-FILE X-FILE.
           MOVE 1 TO R-KEY. MOVE 15 TO R-LN.
           MOVE ALL "B" TO R-REC. REWRITE R-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "REL1 REW=" R-ST.
           MOVE 2 TO R-KEY. MOVE 5 TO R-LN.
           MOVE ALL "D" TO R-REC. REWRITE R-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "REL2 REW=" R-ST.
           MOVE 18 TO X-LN. MOVE "K001" TO X-KEY.
           MOVE ALL "E" TO X-DATA. REWRITE X-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "IDX1 REW=" X-ST.
           MOVE 6 TO X-LN. MOVE "K002" TO X-KEY.
           MOVE ALL "F" TO X-DATA. REWRITE X-REC
               INVALID KEY CONTINUE END-REWRITE
           .
           DISPLAY "IDX2 REW=" X-ST.
           CLOSE R-FILE X-FILE.
           OPEN INPUT R-FILE X-FILE.
           MOVE 1 TO R-KEY. MOVE 0 TO R-LN. READ R-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE R-LN TO R-LN-E
           DISPLAY "REL1 LN=" R-LN-E " " R-REC(1:R-LN).
           MOVE 2 TO R-KEY. MOVE 0 TO R-LN. READ R-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE R-LN TO R-LN-E
           DISPLAY "REL2 LN=" R-LN-E " " R-REC(1:R-LN).
           MOVE "K001" TO X-KEY. MOVE 0 TO X-LN. READ X-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE X-LN TO X-LN-E
           DISPLAY "IDX1 LN=" X-LN-E " " X-REC(1:X-LN).
           MOVE "K002" TO X-KEY. MOVE 0 TO X-LN. READ X-FILE
               INVALID KEY CONTINUE END-READ
           .
           MOVE X-LN TO X-LN-E
           DISPLAY "IDX2 LN=" X-LN-E " " X-REC(1:X-LN).
           CLOSE R-FILE X-FILE.
           EXIT PROGRAM.
       END PROGRAM L1C25E.
