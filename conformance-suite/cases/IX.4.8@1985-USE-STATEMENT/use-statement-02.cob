      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-IX_4_8_4-7
      *> rules: [1985-GR-IX.4.8.4-7]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.4 GR7 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USETEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT AFILE ASSIGN TO AIDX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS AKEY
               FILE STATUS IS AFS.
           SELECT BFILE ASSIGN TO BIDX
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS BKEY
               FILE STATUS IS BFS.
       DATA DIVISION.
       FILE SECTION.
       FD  AFILE
           LABEL RECORDS ARE STANDARD.
       01  AREC.
           02  AKEY    PIC X.
           02  ADATA   PIC X(9).
       FD  BFILE
           LABEL RECORDS ARE STANDARD.
       01  BREC.
           02  BKEY    PIC X.
           02  BDATA   PIC X(9).
       WORKING-STORAGE SECTION.
       77  AFS         PIC XX.
       77  BFS         PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON AFILE.
       A-PARA.
           DISPLAY "USE A " AFS.
           MOVE "Z" TO BKEY.
           READ BFILE.
           DISPLAY "USE A END".
       B-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON BFILE.
       B-PARA.
           DISPLAY "USE B " BFS.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P1.
           OPEN OUTPUT AFILE BFILE.
           MOVE "A" TO AKEY.
           MOVE "DATA" TO ADATA.
           WRITE AREC.
           MOVE "B" TO BKEY.
           MOVE "DATA" TO BDATA.
           WRITE BREC.
           CLOSE AFILE BFILE.
           OPEN INPUT AFILE BFILE.
           MOVE "X" TO AKEY.
           READ AFILE.
           DISPLAY "DONE".
           CLOSE AFILE BFILE.
           EXIT PROGRAM.
       END PROGRAM USETEST.
      *>--- test
      *> id: 1985-SR-IX_4_8_3-3
      *> rules: [1985-SR-IX.4.8.3-3]
      *> portable: unverified
      *>---
      *> §1985:IX.4.8.3 SR3 (THE USE STATEMENT). A refusal: the rule
      *> forbids line 30 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0897 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEDUP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXFILE"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX-KEY.
           SELECT IDX-FILE2 ASSIGN TO "IDXFIL2"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IDX2-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY PIC X(4).
           05 IDX-DATA PIC X(10).
       FD  IDX-FILE2.
       01  IDX2-REC.
           05 IDX2-KEY PIC X(4).
           05 IDX2-DATA PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-ONE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IDX-FILE.
       ERR-ONE-PARA.
           DISPLAY "ERR ONE".
       ERR-TWO SECTION. USE AFTER STANDARD ERROR PROCEDURE ON IDX-FILE.
       ERR-TWO-PARA.
           DISPLAY "ERR TWO".
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: g85_bf27_06
      *> rules: [1985-SR-IX.4.8.3-4]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.3 SR4 - "The words ERROR and EXCEPTION are
      *> synonymous and may be used interchangeably." Two indexed files
      *> in random access mode, declared alike and driven alike; one
      *> declarative is spelled ERROR, the other EXCEPTION.
      *> DERIVATION.
      *>  Each file holds the record with prime key K001 only. A format
      *>  2 READ of K001 succeeds (IX.4.5.4 GR17). A format 2 READ of
      *>  K005 with no INVALID KEY phrase finds no record: IX.1.3.4
      *>  "I-O Status = 23" (randomly access a record that does not
      *>  exist), and IX.1.3.5 GR3 executes the file's USE procedure,
      *>  which shows HANDLER-VIA-...=23. Status 23 is not critical
      *>  (only 3x, 4x and some 9x are), so IX.4.8.4 GR6 returns
      *>  control to the statement after the READ: AFTER-...=23. The
      *>  two legs are identical but for the tag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2706.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g85bf2706a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K1
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "g85bf2706b.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS K2
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1.
           05  K1 PIC X(4).
           05  V1 PIC X(4).
       FD  F2.
       01  R2.
           05  K2 PIC X(4).
           05  V2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "??".
       01  ST2 PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SPELLED-ERROR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       SPELLED-ERROR-PARA.
           DISPLAY "HANDLER-VIA-ERROR=" ST1.
       SPELLED-EXCEPTION-SECT SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F2.
       SPELLED-EXCEPTION-PARA.
           DISPLAY "HANDLER-VIA-EXCEPTION=" ST2.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       P-CREATE.
           OPEN OUTPUT F1 F2.
           MOVE "K001AAAA" TO R1.
           WRITE R1.
           MOVE "K001BBBB" TO R2.
           WRITE R2.
           CLOSE F1 F2.
       P-READ.
           OPEN INPUT F1 F2.
           MOVE "K001" TO K1.
           READ F1.
           DISPLAY "F1-REC=" R1.
           MOVE "K005" TO K1.
           READ F1.
           DISPLAY "AFTER-F1=" ST1.
           MOVE "K001" TO K2.
           READ F2.
           DISPLAY "F2-REC=" R2.
           MOVE "K005" TO K2.
           READ F2.
           DISPLAY "AFTER-F2=" ST2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM G85BF2706.
      *>--- test
      *> id: g85_bf28_03
      *> rules: [1985-SR-IX.4.8.3-5, 1985-SR-IX.4.8.3-6, 1985-GR-IX.4.8.4-4]
      *> accept: [85]
      *>---
      *> §1985:IX.4.8.3 SR5 - mixed organization in one USE
      *> §1985:IX.4.8.3 SR6 - each mode phrase once in DECLARATIVES
      *> §1985:IX.4.8.4 GR4 - an explicit file-name excludes other USEs
      * SR5: the explicit USE names IX-A (indexed, dynamic) and SQ-B
      *   (sequential); the INPUT USE serves SQ-C (sequential) and IX-D
      *   (indexed, random). Fails if the mix is refused or a handler
      *   misses one of its files.
      * SR6: INPUT, OUTPUT, I-O and EXTEND are each specified once;
      *   accepted, and each mode USE fires (steps 3-7, COUNTS line).
      *   Step 5 is a random READ of a missing key in I-O mode, 23.
      * GR4: IX-A is opened I-O and SQ-B opened INPUT while I-O and
      *   INPUT USEs exist; only USE-FILES may run for them (step 1
      *   WRITE of a duplicate prime key in I-O mode, IX.4.9.4 GR17b,
      *   status 22; step 2 READ at end 10).
      * STEPS 3-7: each mode-scoped USE fires once for a file it serves
      *   and that no explicit USE names (GR5 b-e). Statuses: sequential
      *   READ at end 10 (VII.1.3.5); random READ of a missing key 23;
      *   indexed sequential WRITE out of key order in output or extend
      *   mode 21 (IX.4.9.4 GR17a, IX.1.3.4). Each is 1x/2x, NOT
      *   critical (VII.1.3.5: critical values are 'any that begin with
      *   the digit 3 or 4'), so by GR6 control returns to the statement
      *   after the failing one and its DISPLAY line follows the
      *   handler's line.
      * §1985:IX.4.8.4 GR6: a non-critical status returns control to the
      *   next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2803.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-A ASSIGN TO "bf2803a.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS KY-A
               FILE STATUS IS ST-A.
           SELECT SQ-B ASSIGN TO "bf2803b.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-B.
           SELECT SQ-C ASSIGN TO "bf2803c.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-C.
           SELECT IX-D ASSIGN TO "bf2803d.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KY-D
               FILE STATUS IS ST-D.
           SELECT IX-E ASSIGN TO "bf2803e.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KY-E
               FILE STATUS IS ST-E.
           SELECT IX-F ASSIGN TO "bf2803f.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-F
               FILE STATUS IS ST-F.
           SELECT IX-G ASSIGN TO "bf2803g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-G
               FILE STATUS IS ST-G.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-A.
       01  RC-A.
           05 KY-A PIC X(4).
           05 DT-A PIC X(4).
       FD  SQ-B.
       01  RC-B PIC X(8).
       FD  SQ-C.
       01  RC-C PIC X(8).
       FD  IX-D.
       01  RC-D.
           05 KY-D PIC X(4).
           05 DT-D PIC X(4).
       FD  IX-E.
       01  RC-E.
           05 KY-E PIC X(4).
           05 DT-E PIC X(4).
       FD  IX-F.
       01  RC-F.
           05 KY-F PIC X(4).
           05 DT-F PIC X(4).
       FD  IX-G.
       01  RC-G.
           05 KY-G PIC X(4).
           05 DT-G PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       01  ST-B PIC XX.
       01  ST-C PIC XX.
       01  ST-D PIC XX.
       01  ST-E PIC XX.
       01  ST-F PIC XX.
       01  ST-G PIC XX.
       01  WS-STEP PIC 9 VALUE 0.
       01  N-FILES PIC 9 VALUE 0.
       01  N-IN PIC 9 VALUE 0.
       01  N-IO PIC 9 VALUE 0.
       01  N-OUT PIC 9 VALUE 0.
       01  N-EXT PIC 9 VALUE 0.
       01  WS-STEP-E PIC X.
       01  N-FILES-E PIC X.
       01  N-IN-E PIC X.
       01  N-IO-E PIC X.
       01  N-OUT-E PIC X.
       01  N-EXT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-FILES SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON IX-A SQ-B.
       USE-FILES-P.
           ADD 1 TO N-FILES.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-FILES STEP " WS-STEP-E.
       USE-IN SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       USE-IN-P.
           ADD 1 TO N-IN.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-INPUT STEP " WS-STEP-E.
       USE-IO SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON I-O.
       USE-IO-P.
           ADD 1 TO N-IO.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-I-O STEP " WS-STEP-E.
       USE-OUT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       USE-OUT-P.
           ADD 1 TO N-OUT.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-OUTPUT STEP " WS-STEP-E.
       USE-EXT SECTION.
           USE AFTER EXCEPTION PROCEDURE ON EXTEND.
       USE-EXT-P.
           ADD 1 TO N-EXT.
           MOVE WS-STEP TO WS-STEP-E
           DISPLAY "USE-EXTEND STEP " WS-STEP-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       SETUP-P.
           OPEN OUTPUT IX-A.
           MOVE "0001A-01" TO RC-A.
           WRITE RC-A.
           CLOSE IX-A.
           OPEN OUTPUT SQ-B.
           MOVE "B-REC-01" TO RC-B.
           WRITE RC-B.
           CLOSE SQ-B.
           OPEN OUTPUT SQ-C.
           MOVE "C-REC-01" TO RC-C.
           WRITE RC-C.
           CLOSE SQ-C.
           OPEN OUTPUT IX-D.
           MOVE "0001D-01" TO RC-D.
           WRITE RC-D.
           CLOSE IX-D.
           OPEN OUTPUT IX-E.
           MOVE "0001E-01" TO RC-E.
           WRITE RC-E.
           CLOSE IX-E.
           OPEN OUTPUT IX-G.
           MOVE "0005G-01" TO RC-G.
           WRITE RC-G.
           CLOSE IX-G.
           DISPLAY "SETUP " ST-A ST-B ST-C ST-D ST-E ST-G.
       STEP-1.
           MOVE 1 TO WS-STEP.
           OPEN I-O IX-A.
           MOVE "0001A-02" TO RC-A.
           WRITE RC-A.
           DISPLAY "STEP 1 IX-A STATUS " ST-A.
           CLOSE IX-A.
       STEP-2.
           MOVE 2 TO WS-STEP.
           OPEN INPUT SQ-B.
           READ SQ-B.
           READ SQ-B.
           DISPLAY "STEP 2 SQ-B STATUS " ST-B.
           CLOSE SQ-B.
       STEP-3.
           MOVE 3 TO WS-STEP.
           OPEN INPUT SQ-C.
           READ SQ-C.
           READ SQ-C.
           DISPLAY "STEP 3 SQ-C STATUS " ST-C.
           CLOSE SQ-C.
       STEP-4.
           MOVE 4 TO WS-STEP.
           OPEN INPUT IX-D.
           MOVE "0009" TO KY-D.
           READ IX-D.
           DISPLAY "STEP 4 IX-D STATUS " ST-D.
           CLOSE IX-D.
       STEP-5.
           MOVE 5 TO WS-STEP.
           OPEN I-O IX-E.
           MOVE "0008" TO KY-E.
           READ IX-E.
           DISPLAY "STEP 5 IX-E STATUS " ST-E.
           CLOSE IX-E.
       STEP-6.
           MOVE 6 TO WS-STEP.
           OPEN OUTPUT IX-F.
           MOVE "0002F-01" TO RC-F.
           WRITE RC-F.
           MOVE "0001F-02" TO RC-F.
           WRITE RC-F.
           DISPLAY "STEP 6 IX-F STATUS " ST-F.
           CLOSE IX-F.
       STEP-7.
           MOVE 7 TO WS-STEP.
           OPEN EXTEND IX-G.
           MOVE "0007G-02" TO RC-G.
           WRITE RC-G.
           MOVE "0006G-03" TO RC-G.
           WRITE RC-G.
           DISPLAY "STEP 7 IX-G STATUS " ST-G.
           CLOSE IX-G.
       FINISH.
           MOVE N-FILES TO N-FILES-E
           MOVE N-IN TO N-IN-E
           MOVE N-IO TO N-IO-E
           MOVE N-OUT TO N-OUT-E
           MOVE N-EXT TO N-EXT-E
           DISPLAY "COUNTS FILES " N-FILES-E " INPUT " N-IN-E " I-O "
               N-IO-E
               " OUTPUT " N-OUT-E " EXTEND " N-EXT-E.
           EXIT PROGRAM.
       END PROGRAM G85BF2803.
