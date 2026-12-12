      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_5_2
      *> rules: [1985-FMT-IX.4.5.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.2 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "IXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY.
           SELECT DY-FILE ASSIGN TO "IXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05  IX-KEY       PIC X(3).
           05  IX-DATA      PIC X(5).
       FD  DY-FILE
           LABEL RECORDS ARE STANDARD.
       01  DY-REC.
           05  DY-KEY       PIC X(3).
           05  DY-DATA      PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC           PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "001" TO IX-KEY.
           MOVE "ALPHA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           MOVE "002" TO IX-KEY.
           MOVE "BRAVO" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "BAD WRITE".
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           READ IX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WS-REC
           END-READ.
           READ IX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WS-REC
           END-READ.
           READ IX-FILE RECORD INTO WS-REC
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY WS-REC
           END-READ.
           CLOSE IX-FILE.
           OPEN INPUT DY-FILE.
           MOVE "002" TO DY-KEY.
           READ DY-FILE RECORD INTO WS-REC
               KEY IS DY-KEY
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY WS-REC
           END-READ.
           MOVE "009" TO DY-KEY.
           READ DY-FILE RECORD
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND"
           END-READ.
           MOVE "001" TO DY-KEY.
           READ DY-FILE
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY DY-DATA
           END-READ.
           READ DY-FILE NEXT RECORD
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY DY-DATA
           END-READ.
           READ DY-FILE NEXT
               AT END DISPLAY "EOF"
               NOT AT END DISPLAY DY-DATA
           END-READ.
           CLOSE DY-FILE.
           EXIT PROGRAM.
       END PROGRAM RDTEST.
      *>--- test
      *> id: g85_f20_07
      *> rules: [1985-GR-IX.4.5.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.4 GR1 - a READ of an indexed file executes only on
      *> a file open in the input or I-O mode: "The file referenced by
      *> file-name-1 must be open in the input or I-O mode at the time
      *> this statement is executed." X has dynamic access, so both
      *> READ formats are exercised: the keyed READ (format 2) and READ
      *> NEXT (format 1). In the input and the I-O mode each succeeds,
      *> §1985:IX.1.3.4 "The input-output statement is successfully
      *> executed and no further information is available" = 00, with
      *> the record of the key asked for, or the next one (the keyed
      *> READ "sets the file position indicator to the value in the
      *> key of reference", §1985:IX.4.5.4 GR17, so READ NEXT after
      *> K001 gives K002; after OPEN it gives the first). Never opened
      *> and open in the output mode, each READ gets §1985:IX.1.3.4
      *> "The execution of a READ or START statement is attempted on a
      *> file not open in the input or I-O mode" = 47, and neither its
      *> INVALID KEY nor its AT END imperative runs (47 is a logic
      *> error). A compiler that refused the READ in the input or I-O
      *> mode, or let it through in another mode, fails a line.
      *> Continuing after a 4x status with no USE procedure is the
      *> implementor's choice (§1985:IX.1.3.4); WiseOwl continues.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2007.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "g85f2007.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 X-REC.
           02 X-KEY PIC X(4).
           02 X-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "K001" TO X-KEY
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "NOTOPEN-READ=" ST
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "NOTOPEN-READNEXT=" ST
           OPEN OUTPUT X
           MOVE "K001" TO X-KEY
           MOVE "AAAA" TO X-DATA
           WRITE X-REC INVALID KEY DISPLAY "X-WINV" END-WRITE
           MOVE "K002" TO X-KEY
           MOVE "BBBB" TO X-DATA
           WRITE X-REC INVALID KEY DISPLAY "X-WINV" END-WRITE
           MOVE "K001" TO X-KEY
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "OUTPUT-READ=" ST
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "OUTPUT-READNEXT=" ST
           CLOSE X
           OPEN INPUT X
           MOVE "K001" TO X-KEY
           MOVE SPACES TO X-DATA
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "INPUT-READ=" ST " " X-REC
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "INPUT-READNEXT=" ST " " X-REC
           CLOSE X
           OPEN I-O X
           MOVE "K002" TO X-KEY
           MOVE SPACES TO X-DATA
           READ X INVALID KEY DISPLAY "X-RINV" END-READ
           DISPLAY "IO-READ=" ST " " X-REC
           CLOSE X
           OPEN I-O X
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           DISPLAY "IO-READNEXT=" ST " " X-REC
           CLOSE X
           EXIT PROGRAM.
       END PROGRAM G85F2007.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-11-use-85
      *> rules: [1985-GR-IX.4.5.4-1, 1985-GR-IX.4.5.4-11]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:IX.4.5.4 GR1: "The file referenced by file-name-1 must
      *> be open in the input or I-O mode at the time this statement is
      *> executed." §1985:IX.4.5.4 GR11: "the AT END phrase or the
      *> INVALID KEY phrase is ignored, if specified" A random READ
      *> INTO and a READ NEXT of a file open for input succeed (the
      *> phrases are ignored, status 00); the same READ after the file
      *> was closed ends with status 47 (§1985:IX.1.3.4 GRL2.5f). A
      *> use-ends-run test (kb/Work PB6888): the one critical status is
      *> shown inside the USE procedure, which ends the run unit with
      *> STOP RUN, so what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688815.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY     PIC X.
           05  IDX-DATA    PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT         PIC XX.
       01  WS-REC.
           05  WS-KEY      PIC X.
           05  WS-DATA     PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IDX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "A" TO IDX-KEY.
           MOVE "ALPHA" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE A FAILED".
           MOVE "B" TO IDX-KEY.
           MOVE "BRAVO" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE B FAILED".
           MOVE "C" TO IDX-KEY.
           MOVE "CHARL" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE C FAILED".
           CLOSE IDX-FILE.
           OPEN INPUT IDX-FILE.
           MOVE SPACES TO WS-REC.
           MOVE "B" TO IDX-KEY.
           READ IDX-FILE INTO WS-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND " WS-DATA " " WS-STAT
           END-READ.
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NEXT " IDX-DATA " " WS-STAT
           END-READ.
           CLOSE IDX-FILE.
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-10
      *> rules: [1985-GR-IX.4.5.4-10]
      *> accept: [85]
      *>---
      *> §1985:IX.4.5.4 GR10 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATEND1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "IXF"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IXF.
       ERR-PARA.
           DISPLAY "USE EXECUTED " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IXF.
           MOVE "0001" TO IX-KEY.
           MOVE "FIRST" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IXF.
           OPEN INPUT IXF.
           READ IXF AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ1 " IX-KEY.
           READ IXF
               AT END DISPLAY "AT END " WS-STAT
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           DISPLAY "AFTER READ".
           CLOSE IXF.
           OPEN INPUT IXF.
           READ IXF AT END DISPLAY "UNEXPECTED END".
           DISPLAY "READ2 " IX-KEY.
           READ IXF
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           DISPLAY "AFTER USE".
           CLOSE IXF.
           EXIT PROGRAM.
       END PROGRAM ATEND1.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-11
      *> rules: [1985-GR-IX.4.5.4-11]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.4 GR11 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDGR11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IDX-REC.
           05  IDX-KEY     PIC X.
           05  IDX-DATA    PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT         PIC XX.
       01  WS-REC.
           05  WS-KEY      PIC X.
           05  WS-DATA     PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IDX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IDX-FILE.
           MOVE "A" TO IDX-KEY.
           MOVE "ALPHA" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE A FAILED".
           MOVE "B" TO IDX-KEY.
           MOVE "BRAVO" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE B FAILED".
           MOVE "C" TO IDX-KEY.
           MOVE "CHARL" TO IDX-DATA.
           WRITE IDX-REC INVALID KEY DISPLAY "WRITE C FAILED".
           CLOSE IDX-FILE.
           OPEN INPUT IDX-FILE.
           MOVE SPACES TO WS-REC.
           MOVE "B" TO IDX-KEY.
           READ IDX-FILE INTO WS-REC
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "FOUND " WS-DATA " " WS-STAT
           END-READ.
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NEXT " IDX-DATA " " WS-STAT
           END-READ.
           CLOSE IDX-FILE.
           READ IDX-FILE NEXT RECORD
               AT END DISPLAY "AT END"
               NOT AT END DISPLAY "NOT AT END"
           END-READ.
           EXIT PROGRAM.
       END PROGRAM RDGR11.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-12
      *> rules: [1985-GR-IX.4.5.4-12]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.5.4 GR12 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IXREAD.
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
       END PROGRAM IXREAD.
      *>--- test
      *> id: 1985-GR-IX_4_5_4-12-use-85
      *> rules: [1985-GR-IX.4.5.4-12, 1985-GR-IX.4.5.4-3]
      *> accept: [85]
      *> main: yes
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
           STOP RUN.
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
           STOP RUN.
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
