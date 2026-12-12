      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IX_4_7_2
      *> rules: [1985-FMT-IX.4.7.2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.7.2 (THE START STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRT85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO IDXFILE
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FK.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FK PIC X.
           05 FV PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "A" TO FK. MOVE "AAAA" TO FV.
           WRITE FR INVALID KEY DISPLAY "W1 ERR".
           MOVE "C" TO FK. MOVE "CCCC" TO FV.
           WRITE FR INVALID KEY DISPLAY "W2 ERR".
           MOVE "E" TO FK. MOVE "EEEE" TO FV.
           WRITE FR INVALID KEY DISPLAY "W3 ERR".
           CLOSE F.
           OPEN INPUT F.
           MOVE "B" TO FK.
           START F KEY IS EQUAL TO FK
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "STARTED"
           END-START.
           MOVE "B" TO FK.
           START F KEY IS >= FK
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "STARTED"
           END-START.
           READ F NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY FV.
           MOVE "C" TO FK.
           START F KEY IS GREATER THAN FK
               INVALID KEY DISPLAY "INVALID"
               NOT INVALID KEY DISPLAY "STARTED"
           END-START.
           READ F NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY FV.
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM STRT85.
      *>--- test
      *> id: g85_f20_08
      *> rules: [1985-GR-IX.4.7.4-1, 1985-GR-IX.4.7.4-3, 1985-GR-IX.4.7.4-5, 1985-GR-IX.4.7.4-6]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:IX.4.7.4 GR1, GR3, GR5, GR6 - the START statement of the
      *> Indexed I-O module (level 2), on X (dynamic access, RECORD IS
      *> VARYING ... DEPENDING ON XL, prime key X-KEY) and on M
      *> (OPTIONAL, absent, so its OPEN INPUT gives §1985:IX.1.3.4 "An
      *> OPEN statement is successfully executed but the referenced
      *> optional file is not present" = 05).
      *> GR1 "must be open in the input or I-O mode at the time that the
      *> START statement is executed": START never opened and in the
      *> output mode gets §1985:IX.1.3.4 "The execution of a READ or
      *> START statement is attempted on a file not open in the input
      *> or I-O mode" = 47 (NOTOPEN, OUTPUT; no INVALID KEY line, 47 is
      *> a logic error); in the input mode (S1) and the I-O mode (IO)
      *> it succeeds, "The input-output statement is successfully
      *> executed and no further information is available" = 00.
      *> GR3 "does not alter either the content of the record area or
      *> the content of the data item referenced by the data-name
      *> specified in the DEPENDING ON phrase": before S1 and S2 the
      *> record area holds the key asked for and a pattern no record
      *> holds, and XL a length no record has; both are unchanged
      *> after the successful S1 and the failed S2. A START that loaded
      *> the record or set XL fails S1.
      *> GR5 "causes the value of the I-O status associated with
      *> file-name-1 to be updated": the status item is set to 99
      *> before each START and reads 00, 23, 00 and 23 after S1, S2,
      *> IO and S3. 23 is the invalid key value: for S2 by
      *> §1985:IX.4.7.4 GR4 "If the comparison is not satisfied by any
      *> record in the file, the invalid key condition exists" (no key
      *> K009; of the 1985 invalid key values 21 is a sequence error,
      *> 22 a duplicate key, 24 a boundary, so 23); for S3 by
      *> §1985:IX.1.3.4 "A START or random READ statement is attempted
      *> on an optional input file that is not present" = 23.
      *> GR6 "the invalid key condition exists and the execution of the
      *> START statement is unsuccessful": the START on absent M runs
      *> its INVALID KEY imperative (§1985:IX.1.3.5 "control is
      *> transferred to the imperative-statement specified in the
      *> INVALID KEY phrase") and leaves status 23.
      *> The READ NEXT after S1 (R1) shows the START positioned on K002
      *> (GR4a) and XL set to that record's length 8, §1985:VII.3.8.4
      *> GR11 "the contents of the data item referenced by data-name-1
      *> will indicate the number of character positions in the record
      *> just read" (the Indexed I-O RECORD clause is the Sequential
      *> I-O one).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2008.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "g85f2008.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST.
           SELECT OPTIONAL M ASSIGN TO "g85f2008m.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS M-KEY
               FILE STATUS IS ST-M.
       DATA DIVISION.
       FILE SECTION.
       FD X
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS
               DEPENDING ON XL.
       01 X-REC.
           02 X-KEY PIC X(4).
           02 X-DATA PIC X(4).
       FD M.
       01 M-REC.
           02 M-KEY PIC X(4).
           02 M-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 XL PIC 9.
       01 ST PIC XX.
       01 ST-M PIC XX.
       01  XL-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "K001" TO X-KEY
           START X KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "NOTOPEN-INVALID"
           END-START
           DISPLAY "NOTOPEN-START=" ST
           OPEN OUTPUT X
           MOVE 6 TO XL
           MOVE "K001AA" TO X-REC
           WRITE X-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE
           MOVE 8 TO XL
           MOVE "K002BBBB" TO X-REC
           WRITE X-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE
           MOVE "K001" TO X-KEY
           START X KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "OUTPUT-INVALID"
           END-START
           DISPLAY "OUTPUT-START=" ST
           CLOSE X
           OPEN INPUT X
           MOVE "K002ZZZZ" TO X-REC
           MOVE 5 TO XL
           MOVE "99" TO ST
           START X KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "S1-INVALID"
               NOT INVALID KEY DISPLAY "S1-NOT-INVALID"
           END-START
           MOVE XL TO XL-E
           DISPLAY "S1=" ST " " X-REC " " XL-E
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ
           MOVE XL TO XL-E
           DISPLAY "R1=" ST " " X-REC " " XL-E
           MOVE "K009YYYY" TO X-REC
           MOVE 7 TO XL
           MOVE "99" TO ST
           START X KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "S2-INVALID"
               NOT INVALID KEY DISPLAY "S2-NOT-INVALID"
           END-START
           MOVE XL TO XL-E
           DISPLAY "S2=" ST " " X-REC " " XL-E
           CLOSE X
           OPEN I-O X
           MOVE "K000" TO X-KEY
           MOVE "99" TO ST
           START X KEY IS NOT LESS THAN X-KEY
               INVALID KEY DISPLAY "IO-INVALID"
           END-START
           DISPLAY "IO-START=" ST
           CLOSE X
           OPEN INPUT M
           DISPLAY "M-OPEN=" ST-M
           MOVE "99" TO ST-M
           MOVE "K001" TO M-KEY
           START M KEY IS EQUAL TO M-KEY
               INVALID KEY DISPLAY "S3-INVALID"
               NOT INVALID KEY DISPLAY "S3-NOT-INVALID"
           END-START
           DISPLAY "S3=" ST-M
           CLOSE M
           EXIT PROGRAM.
       END PROGRAM G85F2008.
      *>--- test
      *> id: g85_f20_08-use-85
      *> rules: [1985-GR-IX.4.7.4-1, 1985-GR-IX.4.7.4-3, 1985-GR-IX.4.7.4-5, 1985-GR-IX.4.7.4-6]
      *> accept: [85]
      *>---
      *> §1985:IX.4.7.4 GR1: "The file referenced by file-name-1 must
      *> be open in the input or I-O mode at the time that the START
      *> statement is executed." §1985:IX.4.7.4 GR3: "The execution of
      *> the START statement does not alter either the content of the
      *> record area or the content of the data item referenced by the
      *> data-name specified in the DEPENDING ON phrase" §1985:IX.4.7.4
      *> GR6: "the invalid key condition exists and the execution of
      *> the START statement is unsuccessful" START on an absent
      *> OPTIONAL input file is unsuccessful with the invalid key
      *> condition (status 23); START on an open file sets the status
      *> (99 to 00) and leaves the record area and the DEPENDING ON
      *> item as they were; START on a file that is not open ends with
      *> status 47 (§1985:IX.1.3.4 GRL2.5f). A use-ends-run test
      *> (kb/Work PB6888): the one critical status is shown inside the
      *> USE procedure, which ends the run unit with STOP RUN, so what
      *> the implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688823.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "PB688823.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS X-KEY
               FILE STATUS IS ST.
           SELECT OPTIONAL M ASSIGN TO "PB688823M.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS M-KEY
               FILE STATUS IS ST-M.
       DATA DIVISION.
       FILE SECTION.
       FD X
           RECORD IS VARYING IN SIZE FROM 4 TO 8 CHARACTERS
               DEPENDING ON XL.
       01 X-REC.
           02 X-KEY PIC X(4).
           02 X-DATA PIC X(4).
       FD M.
       01 M-REC.
           02 M-KEY PIC X(4).
           02 M-DATA PIC X(4).
       WORKING-STORAGE SECTION.
       01 XL PIC 9.
       01 ST PIC XX.
       01 ST-M PIC XX.
       01 XL-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       X-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON X.
       X-ERR-P.
           DISPLAY "USE " ST.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-PARA SECTION.
       M-1.
           OPEN INPUT M.
           DISPLAY "M-OPEN=" ST-M.
           MOVE "K001" TO M-KEY.
           MOVE "99" TO ST-M.
           START M KEY IS EQUAL TO M-KEY
               INVALID KEY DISPLAY "S3-INVALID"
               NOT INVALID KEY DISPLAY "S3-NOT-INVALID"
           END-START.
           DISPLAY "S3=" ST-M.
           CLOSE M.
           OPEN OUTPUT X.
           MOVE 6 TO XL.
           MOVE "K001AA" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE.
           MOVE 8 TO XL.
           MOVE "K002BBBB" TO X-REC.
           WRITE X-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE.
           CLOSE X.
           OPEN INPUT X.
           MOVE "K002ZZZZ" TO X-REC.
           MOVE 5 TO XL.
           MOVE "99" TO ST.
           START X KEY IS EQUAL TO X-KEY
               INVALID KEY DISPLAY "S1-INVALID"
               NOT INVALID KEY DISPLAY "S1-NOT-INVALID"
           END-START.
           MOVE XL TO XL-E.
           DISPLAY "S1=" ST " " X-REC " " XL-E.
           READ X NEXT RECORD AT END DISPLAY "X-AT-END" END-READ.
           MOVE XL TO XL-E.
           DISPLAY "R1=" ST " " X-REC " " XL-E.
           CLOSE X.
           START X KEY IS EQUAL TO X-KEY.
           EXIT PROGRAM.
       END PROGRAM PB688823.
      *>--- test
      *> id: g85_f15_04
      *> rules: [1985-GR-IX.4.7.4-7]
      *> accept: [85]
      *>---
      *> §1985:IX.4.7.4 GR7 - transfer of control after START by the
      *> presence or absence of INVALID KEY and NOT INVALID KEY, per
      *> §1985:IX.1.3.5 GR2, GR3 and GRL2.2 (the invalid key
      *> condition); every invalid key status begins with 2
      *> (§1985:IX.1.3.4 GRL2.3), so CLASS shows 2.
      *> L1: both phrases, a record matches: NOT INVALID KEY runs.
      *> L2: both phrases, no record matches: INVALID KEY runs, NOT
      *> INVALID KEY is ignored and the USE procedure is not executed.
      *> L3: NOT INVALID KEY only, no match: the USE procedure runs,
      *> NOT INVALID KEY is ignored, control returns to the next
      *> statement (§1985:IX.4.8.4 GR6, status 2x is not critical).
      *> L4: INVALID KEY only, a match: INVALID KEY is ignored.
      *> L5: neither phrase, a match: control goes to the end of the
      *> statement and no USE procedure runs.
      *> L6: neither phrase, no match: the USE procedure runs.
      *> A leg fails if the wrong imperative runs, both run, the USE
      *> procedure runs when INVALID KEY is given or when the START
      *> succeeds, or control does not reach the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1504.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO G85F15X
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE
           LABEL RECORDS ARE STANDARD.
       01  IX-REC.
           05 IX-KEY  PIC X(4).
           05 IX-DATA PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-STAT.
           05 WS-S1 PIC X.
           05 WS-S2 PIC X.
       01  WS-USES PIC 9 VALUE 0.
       01  WS-USES-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-FILE.
       IX-ERR-PARA.
           ADD 1 TO WS-USES.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "USE " WS-USES-E " CLASS " WS-S1.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           MOVE "A001" TO IX-KEY.
           MOVE "ONE" TO IX-DATA.
           WRITE IX-REC.
           MOVE "A003" TO IX-KEY.
           MOVE "THREE" TO IX-DATA.
           WRITE IX-REC.
           MOVE "A005" TO IX-KEY.
           MOVE "FIVE" TO IX-DATA.
           WRITE IX-REC.
           CLOSE IX-FILE.
           OPEN INPUT IX-FILE.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "OPEN " WS-STAT " USES " WS-USES-E.
      * L1
           MOVE "A003" TO IX-KEY.
           START IX-FILE KEY IS EQUAL TO IX-KEY
               INVALID KEY DISPLAY "L1 INVALID"
               NOT INVALID KEY DISPLAY "L1 NOT INVALID " WS-STAT
           END-START.
           DISPLAY "L1 END".
      * L2
           MOVE "A004" TO IX-KEY.
           START IX-FILE KEY IS EQUAL TO IX-KEY
               INVALID KEY DISPLAY "L2 INVALID " WS-S1
               NOT INVALID KEY DISPLAY "L2 NOT INVALID"
           END-START.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "L2 END USES " WS-USES-E.
      * L3
           MOVE "A009" TO IX-KEY.
           START IX-FILE KEY IS GREATER THAN IX-KEY
               NOT INVALID KEY DISPLAY "L3 NOT INVALID"
           END-START.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "L3 END USES " WS-USES-E.
      * L4
           MOVE "A001" TO IX-KEY.
           START IX-FILE KEY IS GREATER THAN IX-KEY
               INVALID KEY DISPLAY "L4 INVALID"
           END-START.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "L4 END " WS-STAT " USES " WS-USES-E.
      * L5
           MOVE "A005" TO IX-KEY.
           START IX-FILE KEY IS NOT LESS THAN IX-KEY.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "L5 END " WS-STAT " USES " WS-USES-E.
      * L6
           MOVE "A006" TO IX-KEY.
           START IX-FILE KEY IS NOT LESS THAN IX-KEY.
           MOVE WS-USES TO WS-USES-E
           DISPLAY "L6 END USES " WS-USES-E.
           CLOSE IX-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F1504.
      *>--- test
      *> id: 1985-SR-IX_4_7_3-2
      *> rules: [1985-SR-IX.4.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.7.3 SR2 (THE START STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STQUAL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IFILE ASSIGN TO "IFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS CUST-KEY OF CUST-REC.
       DATA DIVISION.
       FILE SECTION.
       FD  IFILE.
       01  CUST-REC.
           05  CUST-KEY  PIC X(3).
           05  CUST-NAME PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-REC.
           05  CUST-KEY  PIC X(3).
           05  CUST-NAME PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IFILE.
           MOVE "AAA" TO CUST-KEY OF CUST-REC.
           MOVE "ALFA" TO CUST-NAME OF CUST-REC.
           WRITE CUST-REC INVALID KEY DISPLAY "W1 FAIL".
           MOVE "BBB" TO CUST-KEY OF CUST-REC.
           MOVE "BETA" TO CUST-NAME OF CUST-REC.
           WRITE CUST-REC INVALID KEY DISPLAY "W2 FAIL".
           MOVE "CCC" TO CUST-KEY OF CUST-REC.
           MOVE "GAMA" TO CUST-NAME OF CUST-REC.
           WRITE CUST-REC INVALID KEY DISPLAY "W3 FAIL".
           CLOSE IFILE.
           OPEN INPUT IFILE.
           MOVE "BBB" TO CUST-KEY OF CUST-REC.
           START IFILE KEY IS NOT LESS THAN CUST-KEY OF CUST-REC
               INVALID KEY DISPLAY "START FAIL".
           READ IFILE NEXT RECORD AT END DISPLAY "EOF1".
           DISPLAY CUST-NAME OF CUST-REC.
           READ IFILE NEXT RECORD AT END DISPLAY "EOF2".
           DISPLAY CUST-NAME OF CUST-REC.
           CLOSE IFILE.
           EXIT PROGRAM.
       END PROGRAM STQUAL.
      *>--- test
      *> id: g85_bf10_11
      *> rules: [1985-SR-IX.4.7.3-2]
      *> accept: [85]
      *>---
      *> §1985:IX.4.7.3 SR2 - "Data-name-1 may be qualified." START IF1 KEY IS
      *> ... IK OF IREC, the RECORD KEY (itself qualified); the working-storage
      *> group WK holds another IK ("K000") that START must not use: a START
      *> bound to WK's IK would give GT K001 -> K001 V1 (GT K000), not K002.
      *> Derivation: §1985:IX.4.7.4 GR4 - the file position indicator is set to
      *> the first record whose key satisfies the comparison; READ NEXT returns
      *> it. Records K001, K002, K003.
      *>   GT K001 -> K002 : START from IK OF IREC = "K001" (GREATER THAN).
      *>   NLT K003 -> K003
      *>   GT K003 -> INVALID : no record has a greater key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1011.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "bf1011.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IK OF IREC
               FILE STATUS IS IF-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1
           LABEL RECORDS ARE STANDARD.
       01  IREC.
           05  IK                  PIC X(4).
           05  IV                  PIC X(2).
       WORKING-STORAGE SECTION.
       01  WK.
           05  IK                  PIC X(4) VALUE "K000".
       01  IF-ST                   PIC XX.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT IF1.
           MOVE "K001" TO IK OF IREC.
           MOVE "V1" TO IV.
           WRITE IREC INVALID KEY DISPLAY "W-ERR".
           MOVE "K002" TO IK OF IREC.
           MOVE "V2" TO IV.
           WRITE IREC INVALID KEY DISPLAY "W-ERR".
           MOVE "K003" TO IK OF IREC.
           MOVE "V3" TO IV.
           WRITE IREC INVALID KEY DISPLAY "W-ERR".
           CLOSE IF1.
           OPEN INPUT IF1.
           MOVE "K001" TO IK OF IREC.
           START IF1 KEY IS GREATER THAN IK OF IREC
               INVALID KEY DISPLAY "INVALID".
           READ IF1 NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY "GT K001 -> " IK OF IREC " " IV.
           MOVE "K003" TO IK OF IREC.
           START IF1 KEY IS NOT LESS THAN IK OF IREC
               INVALID KEY DISPLAY "INVALID".
           READ IF1 NEXT RECORD AT END DISPLAY "EOF".
           DISPLAY "NLT K003 -> " IK OF IREC " " IV.
           MOVE "K003" TO IK OF IREC.
           START IF1 KEY IS GREATER THAN IK OF IREC
               INVALID KEY DISPLAY "GT K003 -> INVALID".
           DISPLAY "WK=" IK OF WK.
           CLOSE IF1.
           EXIT PROGRAM.
       END PROGRAM G85BF1011.
      *>--- test
      *> id: 1985-SR-IX_4_7_3-3
      *> rules: [1985-SR-IX.4.7.3-3]
      *> portable: unverified
      *>---
      *> §1985:IX.4.7.3 SR3 (THE START STATEMENT). A refusal: the rule
      *> forbids line 20 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6826 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO IXDISK
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IXK.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IXR.
           05 IXK PIC X(4).
           05 IXD PIC X(20).
       PROCEDURE DIVISION.
       P1.
           OPEN INPUT IXF.
           MOVE "AAAA" TO IXK.
           START IXF KEY IS EQUAL TO IXK.
           CLOSE IXF.
           STOP RUN.
      *>--- test
      *> id: pb5979-start-key-qualified-operand-printed-as-written-85
      *> rules: [1985-SR-IX.4.7.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5979. A refusal at 85. §1985:IX.4.7.3 SR4 (cite.py:
      *> OK): the START operand must be the record key or an item that
      *> begins at the leftmost character position of one. OTHER-PART
      *> OF IREC begins at position 5, after the 4-character key, so
      *> the START is refused. The refusal names the operand as the
      *> programmer wrote it, 'OTHER-PART OF IREC' with its words
      *> apart, never the run-together 'OTHER-PARTOFIREC' that a parse
      *> node's token text prints. A compiler whose refusal prints
      *> the glued text, or that accepts the START, fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5979C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "p5979c.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS KY OF IREC.
       DATA DIVISION.
       FILE SECTION.
       FD IF1.
       01 IREC.
          05 KY PIC X(4).
          05 OTHER-PART PIC X(4).
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       P-1.
           OPEN INPUT IF1
           START IF1 KEY IS EQUAL TO OTHER-PART OF IREC
               INVALID KEY CONTINUE
           END-START
           STOP RUN.
