      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_4_4_4-7
      *> rules: [1985-GR-VII.4.4.4-7]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR7 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  R1 PIC X(5).
       01  R2.
           05 R2A PIC X(3).
           05 R2B PIC X(2).
       WORKING-STORAGE SECTION.
       01  W1.
           05 W1A PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F1.
           MOVE "ABCDE" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 INTO W1 AT END DISPLAY "EOF".
           DISPLAY W1.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM RDINTO.
      *>--- test
      *> id: pb5352-read-into-sequential-cites-1985
      *> rules: [1985-GR-VII.4.4.4-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5352: the refusal names the rule in force at 85.
      *> §1985:VII.4.4.4 GR7: "The INTO phrase may be specified in a
      *> READ statement: a. If only one record description is
      *> subordinate to the file description entry, or b. If all
      *> record-names associated with file-name-1 and the data item
      *> referenced by identifier-1 describe a group item or an
      *> elementary alphanumeric item." F has two records and F-NUM is
      *> numeric: COBOL1994, citing GR7 of the sequential module.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5352S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5352S.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05 F-K PIC X(6).
       01  F-NUM PIC 9(6).
       WORKING-STORAGE SECTION.
       01  WS-RECV PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT F.
           READ F INTO WS-RECV AT END CONTINUE END-READ.
           CLOSE F.
           STOP RUN.
      *>--- test
      *> id: g85_bf25_07
      *> rules: [1985-GR-VII.4.4.4-8]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR8 - READ ... INTO on a sequential file is
      *> the READ followed by a MOVE of the current record.
      *  GR8 a: the same READ without INTO; b: the current record is
      *  moved "according to the rules for the MOVE statement", its
      *  size by the RECORD clause; with RECORD IS VARYING "the
      *  implied move is a group move"; "The implied MOVE statement
      *  does not occur if the execution of the READ statement was
      *  unsuccessful"; subscripting of identifier-1 "is evaluated
      *  after the record has been read"; the record is available in
      *  both areas.
      *  A  F-X: one record PIC X(5) "ABCDE", an elementary MOVE to
      *     W-J8 PIC X(8) JUSTIFIED RIGHT (§1985:VI.5.6.4 GR1 aligns
      *     at the right, space fill on the left): "   ABCDE"; the
      *     record area X-REC still holds "ABCDE".
      *  B  F-V: RECORD IS VARYING 1 TO 10 DEPENDING ON V-LEN, record
      *     "ABC" written with V-LEN 3. The READ sets V-LEN to 3
      *     (§1985:VII.3.8.4 GR11), GR12 a makes those 3 characters
      *     the sender, and the group move ignores the receiver's
      *     editing (§1985:VI.6.19.4 GR5: "filled without consideration
      *     for the individual elementary or group items"): W-ED PIC
      *     XXBXX gets "ABC  ", where an edited move would give
      *     "AB C ".
      *  C  F-S: records "A3" and "B1" read INTO W-E (S-SEQ), S-SEQ
      *     being in the record and set to 2 before the first READ:
      *     the subscript is the value just read, not that 2,
      *     so W-E (3) = "A3" and W-E (1) = "B1"; W-E (2) keeps "..".
      *  D  The next READ of F-S is at end (status 10): no MOVE, so
      *     W-KEEP keeps "KEEP".
      *  A leg fails if the move is skipped, uses the wrong move
      *  kind or size, subscripts before the read, or moves on an
      *  unsuccessful READ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2507.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-X ASSIGN TO "g85bf2507x.dat"
               FILE STATUS IS X-ST.
           SELECT F-V ASSIGN TO "g85bf2507v.dat"
               FILE STATUS IS V-ST.
           SELECT F-S ASSIGN TO "g85bf2507s.dat"
               FILE STATUS IS S-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F-X.
       01  X-REC PIC X(5).
       FD  F-V
           RECORD IS VARYING IN SIZE FROM 1 TO 10 CHARACTERS
               DEPENDING ON V-LEN.
       01  V-REC PIC X(10).
       FD  F-S.
       01  S-REC.
           05 S-K   PIC X.
           05 S-SEQ PIC 9.
       WORKING-STORAGE SECTION.
       01  X-ST   PIC XX.
       01  V-ST   PIC XX.
       01  S-ST   PIC XX.
       01  V-LEN  PIC 99.
       01  W-J8   PIC X(8) JUSTIFIED RIGHT.
       01  W-ED   PIC XXBXX.
       01  W-T.
           05 W-E PIC XX OCCURS 3 TIMES.
       01  W-KEEP PIC X(4).
       01  V-LEN-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F-X.
           MOVE "ABCDE" TO X-REC.
           WRITE X-REC.
           CLOSE F-X.
           MOVE ALL "." TO W-J8.
           OPEN INPUT F-X.
           READ F-X INTO W-J8 AT END DISPLAY "A-END".
           DISPLAY "A=" X-ST " [" W-J8 "] [" X-REC "]".
           CLOSE F-X.
           OPEN OUTPUT F-V.
           MOVE 3 TO V-LEN.
           MOVE "ABC" TO V-REC.
           WRITE V-REC.
           CLOSE F-V.
           MOVE 0 TO V-LEN.
           MOVE ALL "." TO W-ED.
           OPEN INPUT F-V.
           READ F-V INTO W-ED AT END DISPLAY "B-END".
           MOVE V-LEN TO V-LEN-E
           DISPLAY "B=" V-ST " LEN=" V-LEN-E " [" W-ED "]".
           CLOSE F-V.
           OPEN OUTPUT F-S.
           MOVE "A3" TO S-REC.
           WRITE S-REC.
           MOVE "B1" TO S-REC.
           WRITE S-REC.
           CLOSE F-S.
           MOVE ALL "." TO W-T.
           MOVE "KEEP" TO W-KEEP.
           OPEN INPUT F-S.
           MOVE 2 TO S-SEQ.
           READ F-S INTO W-E (S-SEQ) AT END DISPLAY "C1-END".
           READ F-S INTO W-E (S-SEQ) AT END DISPLAY "C2-END".
           DISPLAY "C=" S-ST " [" W-T "]".
           READ F-S INTO W-KEEP AT END DISPLAY "D-END=" S-ST.
           DISPLAY "D=[" W-KEEP "]".
           CLOSE F-S.
           EXIT PROGRAM.
       END PROGRAM G85BF2507.
      *>--- test
      *> id: 1985-GR-VII_4_4_4-9
      *> rules: [1985-GR-VII.4.4.4-9]
      *> accept: [85]
      *>---
      *> §1985:VII.4.4.4 GR9 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REELRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO TAPE01.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE
           LABEL RECORDS ARE STANDARD.
       01  TREC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT TFILE.
           MOVE "REC01" TO TREC.
           WRITE TREC.
           CLOSE TFILE REEL.
           CLOSE TFILE REEL.
           MOVE "REC02" TO TREC.
           WRITE TREC.
           CLOSE TFILE.
           OPEN INPUT TFILE.
       READ-PARA.
           READ TFILE AT END GO TO END-PARA.
           DISPLAY TREC.
           GO TO READ-PARA.
       END-PARA.
           CLOSE TFILE.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM REELRD.
      *>--- test
      *> id: 1985-SR-VII_4_4_3-1
      *> rules: [1985-SR-VII.4.4.3-1]
      *> portable: unverified
      *>---
      *> §1985:VII.4.4.3 SR1 (THE READ STATEMENT). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6827 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDINTO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO INFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE
           LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IN-FILE.
           READ IN-FILE INTO IN-REC
               AT END DISPLAY "EOF".
           CLOSE IN-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VII_4_4_3-2
      *> rules: [1985-SR-VII.4.4.3-2]
      *> portable: unverified
      *>---
      *> §1985:VII.4.4.3 SR2 (THE READ STATEMENT). A refusal: the rule
      *> forbids line 17 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN-FILE ASSIGN TO INFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  IN-FILE
           LABEL RECORDS ARE STANDARD.
       01  IN-REC PIC X(80).
       WORKING-STORAGE SECTION.
       01  WS-EOF PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN INPUT IN-FILE.
           READ IN-FILE.
           CLOSE IN-FILE.
           STOP RUN.
