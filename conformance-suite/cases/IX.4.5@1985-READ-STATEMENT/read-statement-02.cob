      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_5_4-18
      *> rules: [1985-GR-IX.4.5.4-18]
      *> accept: [85]
      *>---
      *> Each WRITE carries INVALID KEY: the file has no USE AFTER
      *> STANDARD EXCEPTION procedure, so §1985:IX.4.9.3 SR3
      *> requires the phrase (kb/Work PB5076).
      *> §1985:IX.4.5.4 GR18 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDLEN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FILE-A ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KEY-A
               FILE STATUS IS STAT-A.
           SELECT FILE-B ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KEY-B
               FILE STATUS IS STAT-B.
       DATA DIVISION.
       FILE SECTION.
       FD  FILE-A
           RECORD IS VARYING IN SIZE FROM 6 TO 20 CHARACTERS.
       01  REC-A.
           05 KEY-A        PIC X(5).
           05 DATA-A       PIC X(15).
       01  REC-A-SHORT.
           05 KEY-A-SHORT  PIC X(5).
           05 DATA-A-SHORT PIC X(3).
       FD  FILE-B
           RECORD IS VARYING IN SIZE FROM 6 TO 20 CHARACTERS.
       01  REC-B.
           05 KEY-B        PIC X(5).
           05 DATA-B       PIC X(15).
       01  REC-B-SHORT.
           05 KEY-B-SHORT  PIC X(5).
           05 DATA-B-SHORT PIC X(3).
       WORKING-STORAGE SECTION.
       01  STAT-A          PIC XX.
       01  STAT-B          PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT FILE-A.
           MOVE "AAAAABBBBBCCCCCDDDDD" TO REC-A.
           WRITE REC-A
               INVALID KEY DISPLAY "INVALID KEY".
           MOVE "ZZZZZYYY" TO REC-A-SHORT.
           WRITE REC-A-SHORT
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE FILE-A.
           OPEN INPUT FILE-B.
           READ FILE-B AT END DISPLAY "EOF".
           DISPLAY STAT-B.
           DISPLAY REC-B.
           READ FILE-B AT END DISPLAY "EOF".
           DISPLAY STAT-B.
           DISPLAY REC-B-SHORT.
           CLOSE FILE-B.
           EXIT PROGRAM.
       END PROGRAM RDLEN.
      *>--- test
      *> id: g85_f25_02
      *> rules: [1985-GR-IX.4.5.4-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR2 - for a file in sequential access mode the
      *> NEXT phrase is optional and has no effect: READ with and
      *> without NEXT, interleaved, walk the file exactly as GR4c/GR4d
      *> select (K001, K002, K003, then the at end condition, status
      *> 10) and NEXT changes neither the record selected nor the at
      *> end outcome. Fails if a NEXT READ skips, repeats or reports at
      *> end early.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2502.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO F2502IX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY. MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K002" TO IX-KEY. MOVE "BRAVO2" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K003" TO IX-KEY. MOVE "CHARL3" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY "N1 " IX-REC.
           READ IX-FILE RECORD AT END DISPLAY "EOF".
           DISPLAY "P2 " IX-REC.
           READ IX-FILE NEXT AT END DISPLAY "EOF".
           DISPLAY "N3 " IX-REC.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "N4 EOF " WS-STAT
               NOT AT END DISPLAY "N4 " IX-REC
           END-READ.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2502.
      *>--- test
      *> id: pb810_read_46_takes_no_at_end-indexed-use-85
      *> rules: [1985-GR-IX.4.5.4-4]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.5.4 GR4: "If the file position indicator indicates
      *> that no valid next record has been established, execution of
      *> the READ statement is unsuccessful." Sequential READs make
      *> K001 and then K003 available (the first greater key each
      *> time), the third is at end (its AT END phrase runs), and a
      *> fourth finds no valid next record established: status 46
      *> (§1985:IX.1.3.4 GRL2.5e.3). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688817.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB688817.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XK
               FILE STATUS IS XFS.
       DATA DIVISION.
       FILE SECTION.
       FD IXF.
       01 IXR.
          02 XK PIC X(4).
          02 XD PIC X(2).
       WORKING-STORAGE SECTION.
       01 XFS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IXF.
       D1P.
           DISPLAY "USE " XFS.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT IXF.
           MOVE "K001V1" TO IXR.
           WRITE IXR INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K003V3" TO IXR.
           WRITE IXR INVALID KEY DISPLAY "W3 INVALID".
           CLOSE IXF.
           OPEN INPUT IXF.
           READ IXF AT END DISPLAY "R1 AT-END " XFS.
           DISPLAY "R1 " XFS " " IXR.
           READ IXF AT END DISPLAY "R2 AT-END " XFS.
           DISPLAY "R2 " XFS " " IXR.
           READ IXF AT END DISPLAY "R3 AT-END " XFS.
           READ IXF.
           STOP RUN.
      *>--- test
      *> id: g85_f25_03
      *> rules: [1985-GR-IX.4.5.4-5]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR5 - the record read is available before
      *> imperative-statement-2 (NOT AT END, leg A) and imperative-
      *> statement-4 (NOT INVALID KEY, leg C) execute, and, where
      *> neither is written, before the statement after the READ (legs
      *> B and D). The data is overwritten with XXXXXX before each
      *> random READ, so a leg fails if the imperative or the next
      *> statement sees the old content instead of the record read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2503.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO F2503IX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-EOF  PIC X VALUE "N".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY. MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K002" TO IX-KEY. MOVE "BRAVO2" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K003" TO IX-KEY. MOVE "CHARL3" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "A EOF"
               NOT AT END DISPLAY "A " IX-REC
           END-READ.
           READ IX-FILE NEXT RECORD AT END DISPLAY "B EOF" END-READ.
           DISPLAY "B " IX-REC.
           MOVE "K003" TO IX-KEY.
           MOVE "XXXXXX" TO IX-DATA.
           READ IX-FILE RECORD
               INVALID KEY DISPLAY "C IK"
               NOT INVALID KEY DISPLAY "C " IX-REC
           END-READ.
           MOVE "K001" TO IX-KEY.
           MOVE "XXXXXX" TO IX-DATA.
           READ IX-FILE RECORD INVALID KEY DISPLAY "D IK" END-READ.
           DISPLAY "D " IX-REC.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2503.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-6
      *> rules: [1985-GR-IX.4.5.4-6]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR6 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDSHARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO IXDATA
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS A-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  REC-A.
           05  A-KEY      PIC X(4).
           05  A-DATA     PIC X(6).
       01  REC-B.
           05  B-KEY      PIC X(4).
           05  B-DATA     PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO A-KEY.
           MOVE "ALPHA1" TO A-DATA.
           WRITE REC-A INVALID KEY DISPLAY "BADWRITE".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           DISPLAY B-KEY.
           DISPLAY B-DATA.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM RDSHARE.
