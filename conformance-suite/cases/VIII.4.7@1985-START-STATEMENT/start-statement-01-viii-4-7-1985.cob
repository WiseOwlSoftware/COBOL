      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VIII_4_7_2
      *> rules: [1985-FMT-VIII.4.7.2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.2 (THE START STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. STRT85.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT REL-FILE ASSIGN TO "RELFILE"
000700         ORGANIZATION IS RELATIVE
000800         ACCESS MODE IS DYNAMIC
000900         RELATIVE KEY IS REL-KEY.
001000 DATA DIVISION.
001100 FILE SECTION.
001200 FD  REL-FILE
001300     LABEL RECORDS ARE STANDARD.
001400 01  REL-REC PIC X(4).
001500 WORKING-STORAGE SECTION.
001600 01  REL-KEY PIC 9(4).
001700 PROCEDURE DIVISION.
001800 MAIN-PARA.
001900     OPEN OUTPUT REL-FILE
002000     MOVE 1 TO REL-KEY
002100     MOVE "REC1" TO REL-REC
002200     WRITE REL-REC INVALID KEY DISPLAY "W1 FAIL" END-WRITE
002300     MOVE 2 TO REL-KEY
002400     MOVE "REC2" TO REL-REC
002500     WRITE REL-REC INVALID KEY DISPLAY "W2 FAIL" END-WRITE
002600     MOVE 3 TO REL-KEY
002700     MOVE "REC3" TO REL-REC
002800     WRITE REL-REC INVALID KEY DISPLAY "W3 FAIL" END-WRITE
002900     CLOSE REL-FILE
003000     OPEN INPUT REL-FILE
003100     MOVE 2 TO REL-KEY
003200     START REL-FILE KEY IS >= REL-KEY
003300         INVALID KEY DISPLAY "START FAIL"
003400         NOT INVALID KEY DISPLAY "START OK"
003500     END-START
003600     READ REL-FILE NEXT RECORD
003700         AT END DISPLAY "EOF"
003800         NOT AT END DISPLAY REL-REC
003900     END-READ
004000     MOVE 9 TO REL-KEY
004100     START REL-FILE KEY IS GREATER THAN REL-KEY
004200         INVALID KEY DISPLAY "NO KEY"
004300         NOT INVALID KEY DISPLAY "BAD"
004400     END-START
004500     CLOSE REL-FILE
004600     EXIT PROGRAM.
       END PROGRAM STRT85.
      *>--- test
      *> id: g85_bf26_04
      *> rules: [1985-GR-VIII.4.7.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VIII.4.7.4 GR1 - START requires the relative file open
      *> in the input or I-O mode. Open INPUT (S-IN) and open I-O
      *> (S-IO) it succeeds with 00 and positions the file for READ
      *> NEXT; open OUTPUT (S-OUT) and not open (S-CLOSED) it fails
      *> with 47 (§1985:VIII.1.3.4, I-O Status = 47, "READ or START
      *> statement is attempted on a file not open in the input or
      *> I-O mode") and the USE procedure runs. WiseOwl COBOL
      *> continues after the critical status (docs/conformance/3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2604.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2604.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       REL-ERR-1.
           DISPLAY "USE " WS-STAT.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-OUT " WS-STAT.
           MOVE 1 TO WS-KEY.
           MOVE "REC-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "REC-02" TO REL-REC.
           WRITE REL-REC.
           MOVE 3 TO WS-KEY.
           MOVE "REC-03" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-CLOSED " WS-STAT.
           OPEN INPUT REL-FILE.
           MOVE 2 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS NOT LESS THAN WS-KEY.
           DISPLAY "S-IN " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 3 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-IO " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85BF2604.
      *>--- test
      *> id: g85_bf26_04-use-85
      *> rules: [1985-GR-VIII.4.7.4-1]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf26_04. §1985:VIII.4.7.4 GR1: "The file referenced by file-name-1 must be open in
      *> the input or I-O mode at the time that the START statement is executed." Opened INPUT and I-O, START succeeds with 00 and
      *> positions the file for READ NEXT; the one critical status of the run, 47, is the START of the CLOSED file, whose record 1
      *> exists (§1985:VIII.1.3.4 "attempted on a file not open in the input or I-O mode"), the last statement, shown by the USE
      *> procedure, which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor). Not a
      *> START of the file open OUTPUT: that file holds no record, so the invalid key condition (23) could apply as well, and
      *> "If more than one value applies, the implementor determines" which (§1985:VIII.1.3.4 p5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B2604U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "bf2604.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-KEY
               FILE STATUS IS WS-STAT.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9(4).
       01  WS-STAT PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-FILE.
       REL-ERR-1.
           DISPLAY "USE " WS-STAT.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "REC-01" TO REL-REC.
           WRITE REL-REC.
           MOVE 2 TO WS-KEY.
           MOVE "REC-02" TO REL-REC.
           WRITE REL-REC.
           MOVE 3 TO WS-KEY.
           MOVE "REC-03" TO REL-REC.
           WRITE REL-REC.
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 2 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS NOT LESS THAN WS-KEY.
           DISPLAY "S-IN " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 3 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "S-IO " WS-STAT.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NEXT " REL-REC.
           CLOSE REL-FILE.
           MOVE 1 TO WS-KEY.
           MOVE "99" TO WS-STAT.
           START REL-FILE KEY IS EQUAL TO WS-KEY.
           DISPLAY "NOT REACHED".
           STOP RUN.
      *>--- test
      *> id: g85_bf31_03
      *> rules: [1985-GR-VIII.4.7.4-10]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.4 GR10 - "The comparison described in general
      *> rule 4 uses the data item referenced by the RELATIVE KEY
      *> phrase of the ACCESS MODE clause associated with file-name-1."
      *> Records 1,2,4,6. S1: START with no KEY phrase (GR2: IS EQUAL
      *> TO implied) and RKEY=4 -> the comparison takes its value from
      *> RKEY, so record 4 qualifies: NOT INVALID KEY and READ NEXT
      *> gives REC04 (GR4a). S2: KEY NOT LESS THAN with RKEY=3 -> first
      *> record >= 3 is 4. S3: KEY GREATER THAN with RKEY=4 -> 6. S4:
      *> EQUAL with RKEY=5 -> no record (GR4b) -> INVALID KEY. S5:
      *> GREATER THAN with RKEY=6 -> none -> INVALID KEY. A START that
      *> compared against anything but the current RKEY value (the
      *> record area, a stale key, the file position) gives a different
      *> line on at least one leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3103.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO "g85bf3103.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RKEY
               FILE STATUS IS RST.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE.
       01  RREC PIC X(5).
       WORKING-STORAGE SECTION.
       77  RKEY PIC 9(4).
       77  RST  PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFILE.
           MOVE 1 TO RKEY.
           MOVE "REC01" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE1 FAIL".
           MOVE 2 TO RKEY.
           MOVE "REC02" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE2 FAIL".
           MOVE 4 TO RKEY.
           MOVE "REC04" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE4 FAIL".
           MOVE 6 TO RKEY.
           MOVE "REC06" TO RREC.
           WRITE RREC INVALID KEY DISPLAY "WRITE6 FAIL".
           CLOSE RFILE.
           OPEN INPUT RFILE.
           MOVE 4 TO RKEY.
           START RFILE
               INVALID KEY DISPLAY "S1 INVALID"
               NOT INVALID KEY DISPLAY "S1 OK"
           END-START.
           READ RFILE NEXT RECORD
               AT END DISPLAY "S1 READ END"
               NOT AT END DISPLAY "S1 READ " RREC
           END-READ.
           MOVE 3 TO RKEY.
           START RFILE KEY IS NOT LESS THAN RKEY
               INVALID KEY DISPLAY "S2 INVALID"
               NOT INVALID KEY DISPLAY "S2 OK"
           END-START.
           READ RFILE NEXT RECORD
               AT END DISPLAY "S2 READ END"
               NOT AT END DISPLAY "S2 READ " RREC
           END-READ.
           MOVE 4 TO RKEY.
           START RFILE KEY IS GREATER THAN RKEY
               INVALID KEY DISPLAY "S3 INVALID"
               NOT INVALID KEY DISPLAY "S3 OK"
           END-START.
           READ RFILE NEXT RECORD
               AT END DISPLAY "S3 READ END"
               NOT AT END DISPLAY "S3 READ " RREC
           END-READ.
           MOVE 5 TO RKEY.
           START RFILE KEY IS EQUAL TO RKEY
               INVALID KEY DISPLAY "S4 INVALID"
               NOT INVALID KEY DISPLAY "S4 OK"
           END-START.
           MOVE 6 TO RKEY.
           START RFILE KEY IS GREATER THAN RKEY
               INVALID KEY DISPLAY "S5 INVALID"
               NOT INVALID KEY DISPLAY "S5 OK"
           END-START.
           CLOSE RFILE.
           EXIT PROGRAM.
       END PROGRAM G85BF3103.
      *>--- test
      *> id: g85_f24_04
      *> rules: [1985-GR-VIII.4.7.4-2]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.4 GR2 - START with no KEY phrase implies IS
      *> EQUAL TO, compared against the RELATIVE KEY item (GR10).
      *> Records 1, 2 and 5 exist. Key 2 positions on record 2
      *> (GREATER would give 5); key 3 is invalid (NOT LESS or
      *> GREATER would find 5); key 5 positions on record 5
      *> (GREATER would be invalid).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2404.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO G85F2404
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS REL-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE
           LABEL RECORDS ARE STANDARD.
       01  REL-REC PIC X(5).
       WORKING-STORAGE SECTION.
       77  REL-KEY PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           MOVE 1 TO REL-KEY.
           MOVE "REC01" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE 2 TO REL-KEY.
           MOVE "REC02" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           MOVE 5 TO REL-KEY.
           MOVE "REC05" TO REL-REC.
           WRITE REL-REC INVALID KEY DISPLAY "WRITE FAIL".
           CLOSE REL-FILE.
           OPEN INPUT REL-FILE.
           MOVE 2 TO REL-KEY.
           START REL-FILE
               INVALID KEY DISPLAY "START2 INVALID"
               NOT INVALID KEY DISPLAY "START2 OK"
           END-START.
           READ REL-FILE NEXT RECORD AT END DISPLAY "EOF2".
           DISPLAY REL-REC.
           MOVE 3 TO REL-KEY.
           START REL-FILE
               INVALID KEY DISPLAY "START3 INVALID"
               NOT INVALID KEY DISPLAY "START3 OK"
           END-START.
           MOVE 5 TO REL-KEY.
           START REL-FILE
               INVALID KEY DISPLAY "START5 INVALID"
               NOT INVALID KEY DISPLAY "START5 OK"
           END-START.
           READ REL-FILE NEXT RECORD AT END DISPLAY "EOF5".
           DISPLAY REL-REC.
           CLOSE REL-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F2404.
      *>--- test
      *> id: g85_f20_06
      *> rules: [1985-GR-VIII.4.7.4-3, 1985-GR-VIII.4.7.4-5, 1985-GR-VIII.4.7.4-6, 1985-GR-VIII.4.7.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.7.4 GR3, GR5, GR6, GR7 - the START statement of
      *> the Relative I-O module (level 2), on R (dynamic access,
      *> RECORD IS VARYING ... DEPENDING ON RL) and on M (OPTIONAL,
      *> absent, so its OPEN INPUT gives §1985:VIII.1.3.4 "An OPEN
      *> statement is successfully executed but the referenced optional
      *> file is not present" = 05).
      *> GR3 "does not alter either the content of the record area or
      *> the content of the data item referenced by the data-name
      *> specified in the DEPENDING ON phrase": before each START on R
      *> the record area holds a pattern record 2 does not hold and RL
      *> a length no record has; S1 and S2 show both unchanged after a
      *> successful and after a failed START. A START that loaded the
      *> record or set RL fails S1.
      *> GR5 "causes the value of the I-O status associated with
      *> file-name-1 to be updated": the status item is set to 99
      *> before each START and reads 00 after the successful one
      *> (§1985:VIII.1.3.4 "The input-output statement is successfully
      *> executed and no further information is available") and 23
      *> after each failed one. 23 is the invalid key value: for S2 by
      *> §1985:VIII.4.7.4 GR4 "If the comparison is not satisfied by
      *> any record in the file, the invalid key condition exists"
      *> (no record 9; of the 1985 invalid key values 22 is a duplicate
      *> write, 24 a boundary, so 23); for S3 by §1985:VIII.1.3.4 "A
      *> START or random READ statement is attempted on an optional
      *> input file that is not present" = 23.
      *> GR6 "the invalid key condition exists and the execution of the
      *> START statement is unsuccessful": the START on absent M runs
      *> its INVALID KEY imperative and leaves status 23.
      *> GR7 transfer of control by the INVALID KEY and NOT INVALID KEY
      *> phrases (§1985:VIII.1.3.5 "control is transferred to the
      *> imperative-statement specified in the INVALID KEY phrase", and
      *> on success "control is transferred to the end of the
      *> input-output statement or to the imperative-statement
      *> specified in the NOT INVALID KEY phrase"): S1 prints only its
      *> NOT INVALID line, S2 and S3 only their INVALID lines. The
      *> READ NEXT after S1 (R1) shows the START positioned on record
      *> 2 (GR4a) and RL then set to its length, §1985:VII.3.8.4 GR11
      *> "after the successful execution of a READ or RETURN statement
      *> for the file, the contents of the data item referenced by
      *> data-name-1 will indicate the number of character positions
      *> in the record just read" (the Relative I-O RECORD clause is
      *> the Sequential I-O one).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2006.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT R ASSIGN TO "g85f2006.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS RK
               FILE STATUS IS ST.
           SELECT OPTIONAL M ASSIGN TO "g85f2006m.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC RELATIVE KEY IS MK
               FILE STATUS IS ST-M.
       DATA DIVISION.
       FILE SECTION.
       FD R
           RECORD IS VARYING IN SIZE FROM 1 TO 8 CHARACTERS
               DEPENDING ON RL.
       01 R-REC PIC X(8).
       FD M.
       01 M-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       01 MK PIC 9(4).
       01 RL PIC 9.
       01 ST PIC XX.
       01 ST-M PIC XX.
       01  RL-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT R
           MOVE 1 TO RK
           MOVE 2 TO RL
           MOVE "AA" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE
           MOVE 2 TO RK
           MOVE 4 TO RL
           MOVE "BBBB" TO R-REC
           WRITE R-REC INVALID KEY DISPLAY "W-INVALID" END-WRITE
           CLOSE R
           OPEN INPUT R
           MOVE "ZZZZZZZZ" TO R-REC
           MOVE 7 TO RL
           MOVE "99" TO ST
           MOVE 2 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "S1-INVALID"
               NOT INVALID KEY DISPLAY "S1-NOT-INVALID"
           END-START
           MOVE RL TO RL-E
           DISPLAY "S1=" ST " " R-REC " " RL-E
           READ R NEXT RECORD AT END DISPLAY "R-AT-END" END-READ
           MOVE RL TO RL-E
           DISPLAY "R1=" ST " " R-REC(1:RL) " " RL-E
           MOVE "YYYYYYYY" TO R-REC
           MOVE 5 TO RL
           MOVE "99" TO ST
           MOVE 9 TO RK
           START R KEY IS EQUAL TO RK
               INVALID KEY DISPLAY "S2-INVALID"
               NOT INVALID KEY DISPLAY "S2-NOT-INVALID"
           END-START
           MOVE RL TO RL-E
           DISPLAY "S2=" ST " " R-REC " " RL-E
           CLOSE R
           OPEN INPUT M
           DISPLAY "M-OPEN=" ST-M
           MOVE "99" TO ST-M
           MOVE 1 TO MK
           START M KEY IS EQUAL TO MK
               INVALID KEY DISPLAY "S3-INVALID"
               NOT INVALID KEY DISPLAY "S3-NOT-INVALID"
           END-START
           DISPLAY "S3=" ST-M
           CLOSE M
           EXIT PROGRAM.
       END PROGRAM G85F2006.
