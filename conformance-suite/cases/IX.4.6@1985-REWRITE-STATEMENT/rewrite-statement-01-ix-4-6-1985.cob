      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_6_2
      *> rules: [1985-FMT-IX.4.6.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.2 (THE REWRITE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IKEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05 IKEY  PIC X(4).
           05 IDATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WREC.
           05 WKEY  PIC X(4).
           05 WDATA PIC X(6).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "K001" TO IKEY.
           MOVE "OLDVAL" TO IDATA.
           WRITE IREC INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE IFILE.
           OPEN I-O IFILE.
           MOVE "K001" TO WKEY.
           MOVE "NEWVAL" TO WDATA.
           REWRITE IREC FROM WREC
               INVALID KEY DISPLAY "REWRITE INVALID"
               NOT INVALID KEY DISPLAY "REWRITE OK"
           END-REWRITE.
           MOVE "K999" TO WKEY.
           MOVE "BADVAL" TO WDATA.
           REWRITE IREC FROM WREC
               INVALID KEY DISPLAY "REWRITE INVALID"
               NOT INVALID KEY DISPLAY "REWRITE OK"
           END-REWRITE.
           MOVE "K001" TO IKEY.
           READ IFILE INVALID KEY DISPLAY "READ FAILED".
           DISPLAY "DATA=" IDATA.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM RWTEST.
      *>--- test
      *> id: l1c26_rewrite_relative_invalid_key-indexed-use-85
      *> rules: [1985-GR-IX.4.6.4-10]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR10: "Transfer of control following the
      *> successful or unsuccessful execution of the REWRITE operation
      *> depends on the presence or absence of the optional INVALID KEY
      *> and NOT INVALID KEY phrases in the REWRITE statement."
      *> §1985:IX.1.3.5 GR3: "If the INVALID KEY phrase is not
      *> specified in the input-output statement, a USE AFTER EXCEPTION
      *> procedure must be associated with the file connector and that
      *> procedure is executed" Arms: A the INVALID KEY arm ran, N the
      *> NOT INVALID KEY arm ran, - neither. A REWRITE of an absent key
      *> (an invalid key condition) takes INVALID KEY, or with that
      *> phrase missing runs the USE procedure; one that succeeds takes
      *> NOT INVALID KEY, else neither. No status is critical.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688818.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB688818.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS IX-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY   PIC X(4).
           05  IX-DATA  PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  DECL-CNT    PIC 9 VALUE 0.
       01  DECL-E      PIC X.
       01  ARM         PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IXF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IXF.
       IXF-ERR-P.
           ADD 1 TO DECL-CNT.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT IXF.
           MOVE "K001" TO IX-KEY.
           MOVE "AAAAAA" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W1 INVALID".
           MOVE "K002" TO IX-KEY.
           MOVE "BBBBBB" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W2 INVALID".
           CLOSE IXF.
           OPEN I-O IXF.
           MOVE "-" TO ARM.
           MOVE "K007" TO IX-KEY.
           MOVE "XXXXXX" TO IX-DATA.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
               NOT INVALID KEY MOVE "N" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C1 DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K001" TO IX-KEY.
           MOVE "CCCCCC" TO IX-DATA.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
               NOT INVALID KEY MOVE "N" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C2 ST=" ST " DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K009" TO IX-KEY.
           REWRITE IX-REC
               NOT INVALID KEY MOVE "N" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C3 DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K002" TO IX-KEY.
           MOVE "DDDDDD" TO IX-DATA.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C4 ST=" ST " DECL=" DECL-E " ARM=" ARM.
           MOVE "-" TO ARM.
           MOVE "K005" TO IX-KEY.
           REWRITE IX-REC
               INVALID KEY MOVE "A" TO ARM
           END-REWRITE.
           MOVE DECL-CNT TO DECL-E.
           DISPLAY "C5 DECL=" DECL-E " ARM=" ARM.
           MOVE "K001" TO IX-KEY.
           READ IXF.
           DISPLAY "R1 ST=" ST " " IX-REC.
           MOVE "K002" TO IX-KEY.
           READ IXF.
           DISPLAY "R2 ST=" ST " " IX-REC.
           CLOSE IXF.
           EXIT PROGRAM.
       END PROGRAM PB688818.
      *>--- test
      *> id: l1c26_rewrite_relative_invalid_key-bounds-use-85
      *> rules: [1985-GR-IX.4.6.4-12]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR12: "the I-O status of the file associated
      *> with record-name-1 is set to a value indicating the cause of
      *> the condition" §1985:IX.1.3.4 p3: "any that begin with the
      *> digit 3 or 4" A REWRITE of a record of 8 characters (inside
      *> the VARYING bounds 5 to 12) succeeds; one of 13 is larger than
      *> the largest allowed, so it is unsuccessful with status 44
      *> (§1985:IX.1.3.4 GRL2.5d.1) and the USE procedure sees the
      *> record area as the program left it. The file itself is not
      *> read back: what the unsuccessful REWRITE left in it can only
      *> be seen by going on past a critical status. A use-ends-run
      *> test (kb/Work PB6888): the one critical status is shown inside
      *> the USE procedure, which ends the run unit with STOP RUN, so
      *> what the implementor does after a critical status
      *> (§1985:IX.1.3.4) decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688819.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT VF ASSIGN TO "PB688819.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS V-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  VF
           RECORD IS VARYING IN SIZE FROM 5 TO 12 CHARACTERS
               DEPENDING ON VL.
       01  V-REC.
           05  V-KEY   PIC X(4).
           05  V-DATA  PIC X(8).
       WORKING-STORAGE SECTION.
       01  ST          PIC XX.
       01  VL          PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       VF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON VF.
       VF-ERR-P.
           DISPLAY "USE " ST " " V-REC.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-S SECTION.
       M-1.
           OPEN OUTPUT VF.
           MOVE "K001AAAAAAAA" TO V-REC.
           MOVE 12 TO VL.
           WRITE V-REC INVALID KEY DISPLAY "W1 INVALID".
           CLOSE VF.
           OPEN I-O VF.
           MOVE "K001BBBB" TO V-REC.
           MOVE 8 TO VL.
           REWRITE V-REC INVALID KEY DISPLAY "RW1 INVALID".
           DISPLAY "RW1 " ST.
           MOVE "K001ZZZZZZZZ" TO V-REC.
           MOVE 13 TO VL.
           REWRITE V-REC.
           EXIT PROGRAM.
       END PROGRAM PB688819.
      *>--- test
      *> id: g85_f16_07
      *> rules: [1985-GR-IX.4.6.4-13, 1985-GR-IX.4.6.4-16, 1985-GR-IX.4.6.4-17]
      *> accept: [85]
      *>---
      *> §1985:IX.4.6.4 GR13 - sequential access: the record replaced
      *> is the one whose prime key equals the last record read. S1
      *> reads A001, changes its data and REWRITEs: 00, and the file
      *> then holds A001NEW1 (CHK lines).
      *> §1985:IX.4.6.4 GR16 - the invalid key condition exists:
      *>  S2  a. sequential access, the prime key (B002 read) changed
      *>      to C003 before the REWRITE (21);
      *>  D1  b. dynamic access, the prime key K009 is in no record
      *>      of the file (23);
      *>  D2  c. the alternate key X001, DUPLICATES not specified,
      *>      equals that of record K001 (22).
      *>  D3  the contrast: K002 with a new alternate key, 00.
      *> §1985:IX.4.6.4 GR17 - on each invalid key the REWRITE is
      *> unsuccessful, nothing is updated (CHK: B002OLD2 and
      *> K002X002D2 are read back unchanged as long as D3 has not
      *> run, no C003 or K009 record exists), the record area keeps
      *> what the program put there (AREA lines) and the I-O status
      *> shows the cause; the INVALID KEY branch runs (IK).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1607.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQF ASSIGN TO "g85f1607s.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS SQ-KEY
               FILE STATUS IS FS.
           SELECT DYNF ASSIGN TO "g85f1607d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS DY-KEY
               ALTERNATE RECORD KEY IS DY-ALT
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  SQF
           LABEL RECORDS ARE STANDARD.
       01  SQREC.
           05 SQ-KEY           PIC X(4).
           05 SQ-DATA          PIC X(6).
       FD  DYNF
           LABEL RECORDS ARE STANDARD.
       01  DYREC.
           05 DY-KEY           PIC X(4).
           05 DY-ALT           PIC X(4).
           05 DY-DATA          PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS                  PIC XX.
       01  BR                  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-LOGIC SECTION.
       M-LOAD.
           OPEN OUTPUT SQF.
           MOVE "A001OLD1" TO SQREC.
           WRITE SQREC INVALID KEY DISPLAY "LOAD IK " FS.
           MOVE "B002OLD2" TO SQREC.
           WRITE SQREC INVALID KEY DISPLAY "LOAD IK " FS.
           CLOSE SQF.
           OPEN OUTPUT DYNF.
           MOVE "K001X001D1" TO DYREC.
           WRITE DYREC INVALID KEY DISPLAY "LOAD IK " FS.
           MOVE "K002X002D2" TO DYREC.
           WRITE DYREC INVALID KEY DISPLAY "LOAD IK " FS.
           CLOSE DYNF.
       M-SEQ.
           OPEN I-O SQF.
           READ SQF AT END DISPLAY "UNEXPECTED AT END".
           MOVE "NEW1" TO SQ-DATA.
           MOVE "NO" TO BR.
           REWRITE SQREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-REWRITE.
           DISPLAY "S1 " FS " " BR.
           READ SQF AT END DISPLAY "UNEXPECTED AT END".
           DISPLAY "READ " FS " " SQREC.
           MOVE "C003" TO SQ-KEY.
           MOVE "BAD2" TO SQ-DATA.
           MOVE "NO" TO BR.
           REWRITE SQREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-REWRITE.
           DISPLAY "S2 " FS " " BR.
           DISPLAY "AREA " SQREC.
           CLOSE SQF.
           OPEN INPUT SQF.
           PERFORM 3 TIMES
               READ SQF AT END DISPLAY "CHK AT END " FS
                   NOT AT END DISPLAY "CHK " SQREC
               END-READ
           END-PERFORM.
           CLOSE SQF.
       M-DYN.
           OPEN I-O DYNF.
           MOVE "K009X009D9" TO DYREC.
           MOVE "NO" TO BR.
           REWRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-REWRITE.
           DISPLAY "D1 " FS " " BR.
           DISPLAY "AREA " DYREC.
           MOVE "K002X001N2" TO DYREC.
           MOVE "NO" TO BR.
           REWRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-REWRITE.
           DISPLAY "D2 " FS " " BR.
           DISPLAY "AREA " DYREC.
           MOVE "K002" TO DY-KEY.
           READ DYNF INVALID KEY DISPLAY "CHK IK " FS
               NOT INVALID KEY DISPLAY "CHK " DYREC
           END-READ.
           MOVE "K002X003D3" TO DYREC.
           MOVE "NO" TO BR.
           REWRITE DYREC INVALID KEY MOVE "IK" TO BR
               NOT INVALID KEY MOVE "NIK" TO BR
           END-REWRITE.
           DISPLAY "D3 " FS " " BR.
           CLOSE DYNF.
           OPEN INPUT DYNF.
           PERFORM 3 TIMES
               READ DYNF NEXT RECORD
                   AT END DISPLAY "CHK AT END " FS
                   NOT AT END DISPLAY "CHK " DYREC
               END-READ
           END-PERFORM.
           CLOSE DYNF.
           EXIT PROGRAM.
       END PROGRAM G85F1607.
      *>--- test
      *> id: g85_f25_04
      *> rules: [1985-GR-IX.4.6.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.6.4 GR2 - sequential-access REWRITE after a
      *> successful READ replaces the record that READ accessed (K002
      *> becomes DELTA4; K001 and K003 unchanged). Fails if another
      *> record changes or the REWRITE is not 00. A second REWRITE with
      *> no READ between breaks the precondition: §1985:IX.1.3.4 status
      *> 43; USE runs and K002 keeps DELTA4. Fails if 43 is not
      *> reported or ECHO55 is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2504.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO F2504IX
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
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       ERR-PARA.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT IX-FILE.
           MOVE "K001" TO IX-KEY. MOVE "ALPHA1" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K002" TO IX-KEY. MOVE "BRAVO2" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           MOVE "K003" TO IX-KEY. MOVE "CHARL3" TO IX-DATA.
           WRITE IX-REC INVALID KEY DISPLAY "W-FAIL".
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           READ IX-FILE AT END DISPLAY "EOF".
           READ IX-FILE AT END DISPLAY "EOF".
           MOVE "DELTA4" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "RW1 IK".
           DISPLAY "RW1 " WS-STAT.
           MOVE "K002" TO IX-KEY.
           MOVE "ECHO55" TO IX-DATA.
           REWRITE IX-REC INVALID KEY DISPLAY "RW2 IK".
           DISPLAY "RW2 " WS-STAT.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE "N" TO WS-EOF.
           PERFORM UNTIL WS-EOF = "Y"
               READ IX-FILE
                   AT END DISPLAY "EOF"
                          MOVE "Y" TO WS-EOF
                   NOT AT END DISPLAY "REC " IX-REC
               END-READ
           END-PERFORM.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2504.
