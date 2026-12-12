      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_5_4-12-use-85
      *> rules: [1985-GR-IX.4.5.4-12, 1985-GR-IX.4.5.4-3]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR12: "the file position indicator is set to
      *> indicate that no valid next record has been established"
      *> §1985:IX.4.5.4 GR3: "The execution of the READ statement
      *> causes the value of the I-O status associated with file-name-1
      *> to be updated." Each READ sets the I-O status (00, then 23 for
      *> the missing key). After that unsuccessful READ no valid next
      *> record is established, so a sequential READ ends with status
      *> 46 (§1985:IX.1.3.4 GRL2.5e). A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688816.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "IXREAD.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  IX-REC.
           05 IX-KEY   PIC X(4).
           05 IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-FS       PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-ERR-PARA.
           DISPLAY "USE PROCEDURE, STATUS " WS-FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "0001FIRST" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID KEY".
           MOVE "0003THIRD" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W3 INVALID KEY".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE NEXT AT END DISPLAY "N1 AT END".
           DISPLAY "READ NEXT " IX-KEY " " WS-FS.
           MOVE "0002" TO IX-KEY.
           READ IX-FILE
               INVALID KEY DISPLAY "READ 0002 INVALID KEY " WS-FS.
           READ IX-FILE NEXT
               AT END DISPLAY "N2 AT END " WS-FS
               NOT AT END DISPLAY "N2 READ " IX-KEY " " WS-FS.
           EXIT PROGRAM.
       END PROGRAM PB688816.
      *>--- test
      *> id: g85_bf29_05
      *> rules: [1985-GR-IX.4.5.4-13, 1985-GR-IX.4.5.4-15, 1985-GR-IX.4.5.4-16]
      *> accept: [85]
      *>---
      * §1985:IX.4.5.4 GR13 - READ ... NEXT on a DYNAMIC indexed file
      * retrieves the next logical record: after OPEN (prime key of
      * reference, §1985:IX.4.4.4 GR10) N1 and N2 give 01 then 02.
      * §1985:IX.4.5.4 GR15 - a format 2 READ with KEY IS R-ALT makes the
      * alternate key the key of reference for that retrieval (A1 finds 02
      * by "CC") and, in dynamic mode, for the format 1 READs after it: A2
      * is the record after CC in ALTERNATE order, DD = 01 (prime order
      * would give 03), and A3 is the at end 10 (DD is the last alternate).
      * §1985:IX.4.5.4 GR16 - a format 2 READ with no KEY phrase makes the
      * PRIME key the key of reference, and in dynamic mode for the READs
      * after it: B1 re-establishes the alternate, B2 reads 01 with no KEY
      * phrase, so B3 must give 02 (prime order); had the alternate stood,
      * B3 would be the at end 10 (nothing follows DD).
      * Prime 01..04 against alternate AA=04 .. DD=01 are exact opposites,
      * so each of A2 and B3 is the answer only one key of reference gives.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2905.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "g85bf2905.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS R-KEY
               ALTERNATE RECORD KEY IS R-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 R-KEY PIC X(2).
           05 R-ALT PIC X(2).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "01DD" TO R.
           WRITE R INVALID KEY DISPLAY "W01 INVALID " FS.
           MOVE "02CC" TO R.
           WRITE R INVALID KEY DISPLAY "W02 INVALID " FS.
           MOVE "03BB" TO R.
           WRITE R INVALID KEY DISPLAY "W03 INVALID " FS.
           MOVE "04AA" TO R.
           WRITE R INVALID KEY DISPLAY "W04 INVALID " FS.
           CLOSE F.
           OPEN INPUT F.
           READ F NEXT AT END DISPLAY "N1 AT END " FS.
           DISPLAY "N1=" FS " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "N2 AT END " FS.
           DISPLAY "N2=" FS " " R-KEY "/" R-ALT.
           CLOSE F.
           OPEN INPUT F.
           MOVE "CC" TO R-ALT.
           READ F KEY IS R-ALT INVALID KEY DISPLAY "A1 INVALID".
           DISPLAY "A1=" FS " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A2 AT END".
           DISPLAY "A2=" FS " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "A3 AT END " FS.
           CLOSE F.
           OPEN INPUT F.
           MOVE "CC" TO R-ALT.
           READ F KEY IS R-ALT INVALID KEY DISPLAY "B1 INVALID".
           DISPLAY "B1=" FS " " R-KEY "/" R-ALT.
           MOVE "01" TO R-KEY.
           READ F INVALID KEY DISPLAY "B2 INVALID".
           DISPLAY "B2=" FS " " R-KEY "/" R-ALT.
           READ F NEXT AT END DISPLAY "B3 AT END " FS.
           DISPLAY "B3=" FS " " R-KEY "/" R-ALT.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM G85BF2905.
      *>--- test
      *> id: g85_bf18_08
      *> rules: [1985-GR-IX.4.5.4-17]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR17 - a format 2 (random) READ of an indexed
      *> file compares the key of reference with the stored records
      *> "until the first record having an equal value is found. In the
      *> case of an alternate key with duplicate values, the first
      *> record found is the first record of a sequence of duplicates
      *> which was released to the mass storage control system (MSCS)."
      *> "If no record can be so identified, the invalid key condition
      *> exists". The records are released (WRITE, random access) in
      *> the prime key order 30, 10, 20 under alternate value XX and 25,
      *> 05 under YY, so a release-order answer and a prime-key-order
      *> answer differ: READ KEY IS IX-ALT finds 30 for XX (not 10) and
      *> 25 for YY (not 05). The prime key leg (KEY phrase absent, the
      *> prime key is the key of reference, §1985:IX.4.5.4 GR16) finds
      *> the one record 20; ZZ and prime key 99 match nothing, so the
      *> INVALID KEY phrase runs. After the XX read, the dynamic access
      *> mode keeps IX-ALT as the key of reference for READ NEXT
      *> (§1985:IX.4.5.4 GR15), which walks the rest of the XX set in
      *> release order (§1985:IX.4.5.4 GR4 e, GR14): 10, 20, then the YY
      *> set 25, 05. Each leg fails if the format 2 READ returns the
      *> lowest prime key of the set, the last one released, or any
      *> record for a value no record holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1808.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "G85BF1808.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT WITH DUPLICATES
               FILE STATUS IS IX-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX.
       01  IX-REC.
           05  IX-KEY PIC XX.
           05  IX-ALT PIC XX.
           05  IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  IX-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX.
           MOVE "30XXREL1" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W30 INVALID".
           MOVE "10XXREL2" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W10 INVALID".
           MOVE "20XXREL3" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W20 INVALID".
           MOVE "25YYREL4" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W25 INVALID".
           MOVE "05YYREL5" TO IX-REC.
           WRITE IX-REC INVALID KEY DISPLAY "W05 INVALID".
           CLOSE IX.
           OPEN INPUT IX.
           MOVE SPACES TO IX-REC.
           MOVE "YY" TO IX-ALT.
           READ IX KEY IS IX-ALT
               INVALID KEY DISPLAY "YY INVALID".
           DISPLAY "ALT-YY " IX-REC.
           MOVE SPACES TO IX-REC.
           MOVE "20" TO IX-KEY.
           READ IX
               INVALID KEY DISPLAY "P20 INVALID".
           DISPLAY "PRIME-20 " IX-REC.
           MOVE "99" TO IX-KEY.
           READ IX
               INVALID KEY DISPLAY "PRIME-99 INVALID KEY".
           MOVE "ZZ" TO IX-ALT.
           READ IX KEY IS IX-ALT
               INVALID KEY DISPLAY "ALT-ZZ INVALID KEY".
           MOVE SPACES TO IX-REC.
           MOVE "XX" TO IX-ALT.
           READ IX KEY IS IX-ALT
               INVALID KEY DISPLAY "XX INVALID".
           DISPLAY "ALT-XX " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "NEXT-1 AT END".
           DISPLAY "NEXT-1 " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "NEXT-2 AT END".
           DISPLAY "NEXT-2 " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "NEXT-3 AT END".
           DISPLAY "NEXT-3 " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "NEXT-4 AT END".
           DISPLAY "NEXT-4 " IX-REC.
           READ IX NEXT RECORD AT END DISPLAY "NEXT-5 AT END".
           CLOSE IX.
           EXIT PROGRAM.
       END PROGRAM G85BF1808.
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       END PROGRAM PB688817.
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
