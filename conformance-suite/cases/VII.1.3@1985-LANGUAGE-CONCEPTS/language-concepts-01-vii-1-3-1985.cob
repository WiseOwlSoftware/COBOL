      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-VII_1_3_1-p1
      *> rules: [1985-GR-VII.1.3.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.1 p1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P06SUC.
      * 1985 VII.1.3.1 p1: the successor order is the WRITE order of
      * the file's creation and changes only when records are added
      * at the end (OPEN EXTEND).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P06SUC.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "CCCC" TO R. WRITE R.
           MOVE "AAAA" TO R. WRITE R.
           MOVE "BBBB" TO R. WRITE R.
           CLOSE F.
           OPEN EXTEND F.
           MOVE "DDDD" TO R. WRITE R.
           CLOSE F.
           OPEN INPUT F.
           PERFORM UNTIL EOF-SW = "Y"
               READ F AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY R
               END-READ
           END-PERFORM.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM P06SUC.
      *>--- test
      *> id: pb5924-seq-update-in-place-85
      *> rules: [1985-GR-VII.1.3.1-p2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VII.1.3.1 (cite.py: OK): "new records cannot be added to the file and each replaced record must be the same size"
      *> Updating a sequential mass storage file in place (OPEN I-O): a same-size
      *> REWRITE succeeds (00), another size fails (44), a WRITE fails (48).
      *> The file's records are variable length (RECORD IS VARYING,
      *> §1985:II.2.1.4.2) so that the records can differ in size: a
      *> fixed length file "can process only this one record size"
      *> (§1985:II.2.1.4.1), which every record description meets.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQINPL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SEQINPL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS.
       01  SREC-A PIC X(10).
       01  SREC-B PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "AAAAAAAAAA" TO SREC-A.
           WRITE SREC-A.
           MOVE "BBBBBBBBBB" TO SREC-A.
           WRITE SREC-A.
           CLOSE SFILE.
           OPEN I-O SFILE.
           DISPLAY "OPEN I-O " WS-STAT.
           READ SFILE AT END CONTINUE END-READ.
           MOVE "CCCCCCCCCC" TO SREC-A.
           REWRITE SREC-A.
           DISPLAY "REWRITE SAME SIZE " WS-STAT.
           READ SFILE AT END CONTINUE END-READ.
           MOVE "DDDDD" TO SREC-B.
           REWRITE SREC-B.
           DISPLAY "REWRITE OTHER SIZE " WS-STAT.
           MOVE "EEEEEEEEEE" TO SREC-A.
           WRITE SREC-A.
           DISPLAY "WRITE IN I-O " WS-STAT.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           PERFORM UNTIL WS-STAT NOT = "00"
               READ SFILE
                   AT END CONTINUE
                   NOT AT END
                       ADD 1 TO WS-N
                       DISPLAY "REC " SREC-A
               END-READ
           END-PERFORM.
           MOVE WS-N TO WS-N-E
           DISPLAY "RECORDS " WS-N-E.
           CLOSE SFILE.
           EXIT PROGRAM.
       END PROGRAM SEQINPL.
      *>--- test
      *> id: pb5924-seq-update-in-place-use-85
      *> rules: [1985-GR-VII.1.3.1-p2]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.5.4 GR10: "is not equal to the number of
      *> character positions in the record being replaced"
      *> A sequential file is updated in place: REWRITE of a record
      *> of the same size replaces it; a record of another size is
      *> refused 44.
      *> The file's records are variable length (RECORD IS VARYING,
      *> §1985:II.2.1.4.2) so that the records can differ in size: a
      *> fixed length file "can process only this one record size"
      *> (§1985:II.2.1.4.1), which every record description meets.
      *> Sibling of the withdrawn pb5924-seq-update-in-place-85
      *> (kb/Work PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQINPLU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "SEQINPLU.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 5 TO 10 CHARACTERS.
       01  SREC-A PIC X(10).
       01  SREC-B PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SFILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           MOVE "AAAAAAAAAA" TO SREC-A.
           WRITE SREC-A.
           MOVE "BBBBBBBBBB" TO SREC-A.
           WRITE SREC-A.
           CLOSE SFILE.
           OPEN I-O SFILE.
           DISPLAY "OPEN I-O " WS-STAT.
           READ SFILE AT END CONTINUE END-READ.
           MOVE "CCCCCCCCCC" TO SREC-A.
           REWRITE SREC-A.
           DISPLAY "REWRITE SAME SIZE " WS-STAT.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           PERFORM UNTIL WS-STAT NOT = "00"
               READ SFILE
                   AT END CONTINUE
                   NOT AT END
                       ADD 1 TO WS-N
                       DISPLAY "REC " SREC-A
               END-READ
           END-PERFORM.
           MOVE WS-N TO WS-N-E
           DISPLAY "RECORDS " WS-N-E.
           CLOSE SFILE.
           OPEN I-O SFILE.
           READ SFILE AT END CONTINUE END-READ.
           MOVE "DDDDD" TO SREC-B.
           REWRITE SREC-B.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM SEQINPLU.
      *>--- test
      *> id: 1985-GR-VII_1_3_4-p1
      *> rules: [1985-GR-VII.1.3.4-p1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.4 p1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-12.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P07FPI.
      * 1985 VII.1.3.4 p1: the file position indicator is affected
      * only by CLOSE, OPEN and READ: a REWRITE between two READs
      * leaves it, so the second READ gets the second record.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P07FPI.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "R1R1" TO R. WRITE R.
           MOVE "R2R2" TO R. WRITE R.
           MOVE "R3R3" TO R. WRITE R.
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "EOF".
           DISPLAY "READ1 " R " " FS.
           MOVE "XXXX" TO R.
           REWRITE R.
           DISPLAY "REWRITE " FS.
           READ F AT END DISPLAY "EOF".
           DISPLAY "READ2 " R " " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF".
           DISPLAY "AGAIN " R.
           READ F AT END DISPLAY "EOF".
           DISPLAY "AGAIN " R.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM P07FPI.
      *>--- test
      *> id: g85_bf18_01
      *> rules: [1985-GR-VII.1.3.5-1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5 GR1 - "Successful Completion. The input-output
      *> statement was successfully executed." Every OPEN, WRITE, CLOSE,
      *> READ and REWRITE below on a sequential file succeeds, so each
      *> reports the Successful Completion value 00 (§1985:VII.1.3.5
      *> GRL2.1 item a), and by the clause's own text no USE AFTER
      *> STANDARD EXCEPTION procedure runs for it: "If one of the
      *> conditions listed under the heading Successful Completion ...
      *> results, no such procedure will be executed" (§1985:VII.1.3.5).
      *> USE-COUNT stays 0 through every successful statement. The last
      *> READ hits the at end condition with no AT END phrase, which is
      *> NOT successful (§1985:VII.4.4.4 GR10c, so the procedure runs
      *> once: that leg proves the declarative is live, so the 0 cannot
      *> pass by a procedure that never fires. Each leg fails if a
      *> successful statement reports anything but 00, runs the USE
      *> procedure, or loses a record written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1801.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "G85BF1801.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS SQ-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ.
       01  SQ-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  SQ-ST PIC XX.
       01  USE-COUNT PIC 9 VALUE 0.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       SQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SQ.
       SQ-ERR-PARA.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE RAN " SQ-ST.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT SQ.
           DISPLAY "OPEN-OUTPUT " SQ-ST.
           MOVE "REC001" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "WRITE-1 " SQ-ST.
           MOVE "REC002" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "WRITE-2 " SQ-ST.
           CLOSE SQ.
           DISPLAY "CLOSE-1 " SQ-ST.
           OPEN EXTEND SQ.
           DISPLAY "OPEN-EXTEND " SQ-ST.
           MOVE "REC003" TO SQ-REC.
           WRITE SQ-REC.
           DISPLAY "WRITE-3 " SQ-ST.
           CLOSE SQ.
           DISPLAY "CLOSE-2 " SQ-ST.
           OPEN I-O SQ.
           DISPLAY "OPEN-I-O " SQ-ST.
           READ SQ.
           DISPLAY "READ-1 " SQ-ST " " SQ-REC.
           MOVE "REC01X" TO SQ-REC.
           REWRITE SQ-REC.
           DISPLAY "REWRITE " SQ-ST.
           CLOSE SQ.
           DISPLAY "CLOSE-3 " SQ-ST.
           OPEN INPUT SQ.
           DISPLAY "OPEN-INPUT " SQ-ST.
           READ SQ.
           DISPLAY "READ-A " SQ-ST " " SQ-REC.
           READ SQ.
           DISPLAY "READ-B " SQ-ST " " SQ-REC.
           READ SQ.
           DISPLAY "READ-C " SQ-ST " " SQ-REC.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE-COUNT " USE-COUNT-E.
           READ SQ.
           DISPLAY "AT-END " SQ-ST.
           MOVE USE-COUNT TO USE-COUNT-E
           DISPLAY "USE-COUNT " USE-COUNT-E.
           CLOSE SQ.
           DISPLAY "CLOSE-4 " SQ-ST.
           EXIT PROGRAM.
       END PROGRAM G85BF1801.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-3
      *> rules: [1985-GR-VII.1.3.5-3]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5 GR3 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PERMERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO DISK1
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-PARA.
           DISPLAY "USE ENTERED " WS-STAT.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1 WITH LOCK.
           DISPLAY "CLOSED " WS-STAT.
           OPEN INPUT F1.
           EXIT PROGRAM.
       END PROGRAM PERMERR.
      *>--- test
      *> id: g85_f15_01
      *> rules: [1985-GR-VII.1.3.5-3]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.1.3.5 GR3 - permanent error: any specified exception
      *> procedures are executed. Legs: (a) CLOSE WITH LOCK then OPEN
      *> INPUT fails with the permanent-error status 38 and the USE
      *> procedure runs; (b) OPEN INPUT of a non-optional file that is
      *> not present fails with 35 and the USE procedure runs. Each OPEN
      *> is then repeated once. A failed OPEN leaves the connector
      *> closed, which is WiseOwl COBOL's documented corrected state
      *> (docs/conformance/7/DOC-A.1-105), so the second OPEN is a fresh
      *> OPEN that meets the same lock or absence again and runs the USE
      *> procedure again; it does not witness persistence. A leg fails
      *> if the OPEN succeeds, if the status is not the derived 38 or
      *> 35, or if the USE procedure is skipped. NOT WITNESSED: the
      *> third sentence of §1985:VII.1.3.5 GR3 (the condition 'remains
      *> in effect for all subsequent input-output operations'). In this
      *> module it is reached only through a 3x status on an open
      *> connector ('30', or the implementor-bounded '34'), and neither
      *> can be raised deterministically at --std 85 on this host. This
      *> case does not cover that clause. Control continuing after the
      *> USE procedure for a critical status is the implementor's choice
      *> (§1985:VII.4.6.4 GR6), and WiseOwl COBOL continues with the
      *> next statement (docs/conformance/3.5, kb/Work PB5591). Statuses
      *> 35 and 38: §1985:VII.1.3.5 GRL2.3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1501.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO G85F15SA
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT1.
           SELECT F2 ASSIGN TO G85F15SN
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1
           LABEL RECORDS ARE STANDARD.
       01  F1-REC PIC X(10).
       FD  F2
           LABEL RECORDS ARE STANDARD.
       01  F2-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT1 PIC XX VALUE SPACES.
       01  WS-STAT2 PIC XX VALUE SPACES.
       01  WS-USES1 PIC 9 VALUE 0.
       01  WS-USES2 PIC 9 VALUE 0.
       01  WS-USES1-E PIC X.
       01  WS-USES2-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR1-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR1-PARA.
           ADD 1 TO WS-USES1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "USE F1 " WS-USES1-E " STATUS " WS-STAT1.
       ERR2-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F2.
       ERR2-PARA.
           ADD 1 TO WS-USES2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "USE F2 " WS-USES2-E " STATUS " WS-STAT2.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           MOVE "ABCDEFGHIJ" TO F1-REC.
           WRITE F1-REC.
           DISPLAY "WRITE F1 " WS-STAT1.
           CLOSE F1 WITH LOCK.
           DISPLAY "CLOSE F1 " WS-STAT1.
           OPEN INPUT F1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "OPEN F1 #1 " WS-STAT1 " USES " WS-USES1-E.
           OPEN INPUT F1.
           MOVE WS-USES1 TO WS-USES1-E
           DISPLAY "OPEN F1 #2 " WS-STAT1 " USES " WS-USES1-E.
           OPEN INPUT F2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "OPEN F2 #1 " WS-STAT2 " USES " WS-USES2-E.
           OPEN INPUT F2.
           MOVE WS-USES2 TO WS-USES2-E
           DISPLAY "OPEN F2 #2 " WS-STAT2 " USES " WS-USES2-E.
           EXIT PROGRAM.
       END PROGRAM G85F1501.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-4
      *> rules: [1985-GR-VII.1.3.5-4]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5 GR4 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGERR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO SEQDATA
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE.
       01  SEQ-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT.
           02 WS-STAT-1 PIC X.
           02 WS-STAT-2 PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SEQ-FILE.
       ERR-PARA.
           DISPLAY "IN DECLARATIVE " WS-STAT-1.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           CLOSE SEQ-FILE.
           EXIT PROGRAM.
       END PROGRAM LOGERR.
      *>--- test
      *> id: g85_f16_01
      *> rules: [1985-GR-VII.1.3.5-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.1.3.5 GR4 - the logic error class of a sequential
      *> file: an input-output statement unsuccessfully executed as a
      *> result of an improper sequence of input-output operations.
      *> Each leg makes one improper sequence that only one of the
      *> 4x values of §1985:VII.1.3.5 GRL2.4 names (41 OPEN of an
      *> open file, 47 READ of a file open OUTPUT, 42 CLOSE of a
      *> closed file, 48 WRITE of a closed file, 49 REWRITE of a file
      *> open INPUT after a successful READ, 46 READ after the at end
      *> condition, 43 REWRITE in I-O mode with no READ before it).
      *> The second cause GR4 names, violating a limit defined by the
      *> user, is leg L44 on file SV: a WRITE of 3 characters where
      *> RECORD IS VARYING allows 4 to 10 is unsuccessful
      *> (§1985:VII.3.8.4 GR10, §1985:VII.4.7.4 GR8) with 44
      *> (§1985:VII.1.3.5 GRL2.4 d, item 1, level-2 text).
      *> Every leg must show status key 1 = 4 and the USE procedure
      *> for the file (§1985:VII.4.6.4 GR5a. After a critical status
      *> the implementor determines the action (§1985:VII.4.6.4 GR6);
      *> WiseOwl COBOL continues with the next executable statement
      *> (docs/conformance/3.5). A leg fails if the statement succeeds
      *> (status 0x), takes another class, or the USE procedure does
      *> not run (UCNT counts its runs: 9, the at end 10 included).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1601.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "g85f1601.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT SV ASSIGN TO "g85f1601v.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SF
           LABEL RECORDS ARE STANDARD.
       01  SREC                PIC X(10).
       FD  SV
           LABEL RECORDS ARE STANDARD
           RECORD IS VARYING IN SIZE FROM 4 TO 10 CHARACTERS
               DEPENDING ON RL.
       01  SVREC               PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS.
           05 FS-1             PIC X.
           05 FS-2             PIC X.
       01  UCNT                PIC 9 VALUE 0.
       01  RL                  PIC 99.
       01  UCNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON SF SV.
       D-SF-P.
           ADD 1 TO UCNT.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       M-41.
           OPEN OUTPUT SF.
           DISPLAY "OPEN1 " FS.
           OPEN OUTPUT SF.
           DISPLAY "L41 " FS " KEY1 " FS-1.
       M-47.
           MOVE "REC1" TO SREC.
           WRITE SREC.
           DISPLAY "W1 " FS.
           READ SF.
           DISPLAY "L47 " FS " KEY1 " FS-1.
       M-42.
           CLOSE SF.
           DISPLAY "C1 " FS.
           CLOSE SF.
           DISPLAY "L42 " FS " KEY1 " FS-1.
       M-48.
           MOVE "REC2" TO SREC.
           WRITE SREC.
           DISPLAY "L48 " FS " KEY1 " FS-1.
       M-49.
           OPEN INPUT SF.
           DISPLAY "OPEN2 " FS.
           READ SF.
           DISPLAY "R1 " FS " " SREC.
           REWRITE SREC.
           DISPLAY "L49 " FS " KEY1 " FS-1.
       M-46.
           READ SF.
           DISPLAY "R2 " FS.
           READ SF.
           DISPLAY "L46 " FS " KEY1 " FS-1.
           CLOSE SF.
       M-43.
           OPEN I-O SF.
           DISPLAY "OPEN3 " FS.
           REWRITE SREC.
           DISPLAY "L43 " FS " KEY1 " FS-1.
           CLOSE SF.
       M-44.
           OPEN OUTPUT SV.
           MOVE "A001" TO SVREC.
           MOVE 3 TO RL.
           WRITE SVREC.
           DISPLAY "L44 " FS " KEY1 " FS-1.
           CLOSE SV.
           MOVE UCNT TO UCNT-E
           DISPLAY "UCNT " UCNT-E.
           EXIT PROGRAM.
       END PROGRAM G85F1601.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-5
      *> rules: [1985-GR-VII.1.3.5-5]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5 GR5 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOSTAT9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO SEQFILE
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE
           LABEL RECORDS ARE STANDARD.
       01  SREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SFILE.
           DISPLAY WS-STAT.
           MOVE "ABCDEFGHIJ" TO SREC.
           WRITE SREC.
           DISPLAY WS-STAT.
           CLOSE SFILE.
           DISPLAY WS-STAT.
           OPEN INPUT SFILE.
           DISPLAY WS-STAT.
           READ SFILE AT END CONTINUE END-READ.
           DISPLAY WS-STAT.
           READ SFILE AT END CONTINUE END-READ.
           DISPLAY WS-STAT.
           CLOSE SFILE.
           DISPLAY WS-STAT.
           EXIT PROGRAM.
       END PROGRAM IOSTAT9.
      *>--- test
      *> id: pb5882_io_status_1985_values
      *> rules: [1985-GR-VII.1.3.5-5, 1985-GR-VII.1.3.5-L2.1, 1985-GR-VII.1.3.5-L2.5, 1985-GR-VII.4.4.4-13, 1985-GR-VII.1.3.5-p5]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (99 on P5882LS.DAT), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
      *> §1985:VII.1.3.5 gives "a list of the values placed in the I-O
      *> status for the previously named conditions" and makes a
      *> condition the implementor adds an "Implementor-Defined Condition
      *> With Unsuccessful Completion", 9x (§1985:C.2 item 48). LSF is a
      *> sequential file framed by the implementor-name LINE-SEQUENTIAL
      *> (§1985:VII.2.8.4 GR3; kb/Work PB5844); RAWF writes its lines raw
      *> (a fixed-length record sequential file adds nothing to its
      *> records, DOC-A.1-146). The program is told only 1985 values
      *> (kb/Work PB5882; docs/FILES_DESIGN.md D33; the conformance
      *> statement's section 3.13):
      *> - R1: a line holding a character outside the line character
      *>   set (SOH) is a successful READ of which 1985 says no more,
      *>   "successfully executed and no further information is
      *>   available": 00, never 09. LL holds its length, 4.
      *> - R2: a line of five characters: 00, length 5.
      *> - R3: a line of twelve characters into a record of at most
      *>   eight: §1985:VII.4.4.4 GR13, "the record is truncated on the
      *>   right to the maximum size ... the READ statement is
      *>   successful and an I-O status is set indicating a record
      *>   length conflict has occurred": 04, never 06; the record area
      *>   holds ABCDEFGH and LL 8. Each READ is successful, so its NOT
      *>   AT END phrase runs and no USE procedure does (§1985:VII.1.3.5:
      *>   "If one of the conditions listed under the heading
      *>   'Successful Completion' ... results, no such procedure will
      *>   be executed").
      *> - W1: a WRITE whose record holds the line delimiter is
      *>   unsuccessful, a condition no 1985 value names, so its 9x:
      *>   99 (never 71). The USE procedure runs and sees 99 in the
      *>   FILE STATUS item before the statement after the WRITE.
      *> - W2: the next WRITE is successful, 00, and the file then holds
      *>   only that record: the unsuccessful WRITE wrote nothing, so a
      *>   READ gives GOOD (00) and the next READ the at end condition
      *>   (10), whose AT END phrase runs and no USE procedure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5882LS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS LFC IS 11 SOHC IS 2.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LSF ASSIGN TO "P5882LS.DAT"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL
               FILE STATUS IS FSL.
           SELECT RAWF ASSIGN TO "P5882LS.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FSR.
       DATA DIVISION.
       FILE SECTION.
       FD  LSF
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON LL.
       01  LREC        PIC X(8).
       FD  RAWF.
       01  RREC        PIC X(24).
       WORKING-STORAGE SECTION.
       01  FSL         PIC XX.
       01  FSR         PIC XX.
       01  LL          PIC 99.
       01  LL-E PIC Z9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LSF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON LSF.
       LSF-ERR-PARA.
           DISPLAY "USE " FSL.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
      * three lines, written raw: XY<SOH>Z, FINE!, ABCDEFGHIJKL
           MOVE "XY" TO RREC (1:2).
           MOVE SOHC TO RREC (3:1).
           MOVE "Z" TO RREC (4:1).
           MOVE LFC TO RREC (5:1).
           MOVE "FINE!" TO RREC (6:5).
           MOVE LFC TO RREC (11:1).
           MOVE "ABCDEFGHIJKL" TO RREC (12:12).
           MOVE LFC TO RREC (24:1).
           OPEN OUTPUT RAWF.
           WRITE RREC.
           CLOSE RAWF.
           DISPLAY "RF " FSR.
           OPEN INPUT LSF.
           READ LSF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "NAE".
           MOVE LL TO LL-E
           DISPLAY "R1 " FSL " " LL-E " " LREC (1:2) LREC (4:1).
           READ LSF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "NAE".
           MOVE LL TO LL-E
           DISPLAY "R2 " FSL " " LL-E " " LREC (1:5).
           READ LSF AT END DISPLAY "EOF"
               NOT AT END DISPLAY "NAE".
           MOVE LL TO LL-E
           DISPLAY "R3 " FSL " " LL-E " " LREC.
           CLOSE LSF.
           OPEN OUTPUT LSF.
           MOVE 5 TO LL.
           MOVE "AB" TO LREC (1:2).
           MOVE LFC TO LREC (3:1).
           MOVE "CD" TO LREC (4:2).
           WRITE LREC.
           DISPLAY "W1 " FSL.
           MOVE 4 TO LL.
           MOVE "GOOD" TO LREC.
           WRITE LREC.
           DISPLAY "W2 " FSL.
           CLOSE LSF.
           OPEN INPUT LSF.
           READ LSF AT END DISPLAY "EOF".
           MOVE LL TO LL-E
           DISPLAY "R4 " FSL " " LL-E " " LREC (1:4).
           READ LSF AT END DISPLAY "EOF".
           DISPLAY "R5 " FSL.
           CLOSE LSF.
           EXIT PROGRAM.
       END PROGRAM P5882LS.
      *>--- test
      *> id: 1985-GR-VII_1_3_5-L2_1
      *> rules: [1985-GR-VII.1.3.5-L2.1]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5 GRL2.1 (LANGUAGE CONCEPTS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4OK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL F1 ASSIGN TO "C4F1.DAT"
               FILE STATUS IS ST1.
           SELECT OPTIONAL F2 ASSIGN TO "C4F2.DAT"
               FILE STATUS IS ST2.
           SELECT OPTIONAL F3 ASSIGN TO "C4F3.DAT"
               FILE STATUS IS ST3.
           SELECT F4 ASSIGN TO "C4F4.DAT"
               FILE STATUS IS ST4.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F4.
       01  R4 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "XX".
       01  ST2 PIC XX VALUE "XX".
       01  ST3 PIC XX VALUE "XX".
       01  ST4 PIC XX VALUE "XX".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F4.
           DISPLAY "F4 OPEN OUTPUT " ST4.
           MOVE "XX" TO ST4.
           MOVE "ABCD" TO R4.
           WRITE R4.
           DISPLAY "F4 WRITE " ST4.
           MOVE "XX" TO ST4.
           CLOSE F4.
           DISPLAY "F4 CLOSE " ST4.
           MOVE "XX" TO ST4.
           OPEN INPUT F4.
           DISPLAY "F4 OPEN INPUT " ST4.
           MOVE "XX" TO ST4.
           MOVE SPACES TO R4.
           READ F4 AT END DISPLAY "F4 AT END".
           DISPLAY "F4 READ " ST4 " " R4.
           CLOSE F4.
           OPEN INPUT F1.
           DISPLAY "F1 OPEN INPUT " ST1.
           MOVE "XX" TO ST1.
           CLOSE F1.
           DISPLAY "F1 CLOSE " ST1.
           OPEN I-O F2.
           DISPLAY "F2 OPEN I-O " ST2.
           CLOSE F2.
           MOVE "XX" TO ST2.
           OPEN INPUT F2.
           DISPLAY "F2 OPEN INPUT " ST2.
           CLOSE F2.
           OPEN EXTEND F3.
           DISPLAY "F3 OPEN EXTEND " ST3.
           MOVE "WXYZ" TO R3.
           WRITE R3.
           DISPLAY "F3 WRITE " ST3.
           CLOSE F3.
           MOVE "XX" TO ST3.
           OPEN INPUT F3.
           DISPLAY "F3 OPEN INPUT " ST3.
           MOVE SPACES TO R3.
           READ F3 AT END DISPLAY "F3 AT END".
           DISPLAY "F3 READ " ST3 " " R3.
           CLOSE F3.
           EXIT PROGRAM.
       END PROGRAM C4OK.
