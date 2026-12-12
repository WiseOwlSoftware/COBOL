      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb370_use_file_beats_mode-use2-85
      *> rules: [1985-GR-VIII.4.8.4-5]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of pb370_use_file_beats_mode, the F2 leg. §1985:VIII.4.8.4 GR5: the procedures of a USE statement
      *> "are executed by the input-output control system after completion of the standard input-output exception routine upon the
      *> unsuccessful execution of an input-output operation"; a. a file-name-1 USE runs for that file, b. an INPUT USE for a file
      *> open in the input mode. The OPEN INPUT of the absent file ends with 35, the one critical status of the run; F2 is named by no USE procedure, so the INPUT procedure runs. The
      *> procedure ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor), so the line it
      *> displays shows which procedure ran.
      *> ISO §2023:14.9.49.4 GR5: "Within a given procedure division, a USE
      *> statement specifying file-name-1 takes precedence over any USE
      *> statements specifying an INPUT, OUTPUT, I-O, or EXTEND phrase."
      *> GR3: "The first declarative that satisfies the selection
      *> criteria is executed and no other declaratives are executed",
      *> with a) (file-name-1 specified) examined before b) (not
      *> specified); and GR6 b) runs an INPUT procedure for a file
      *> opened in the input mode "except those files referenced by
      *> file-name-1 in another USE statement specifying the same
      *> condition". The two declaratives are written MODE FIRST, FILE
      *> SECOND, so a selection by source order would run the mode one;
      *> the rule's precedence is by tier, not by order.
      *>   F2  absent, opened INPUT, no file-scoped USE names it: the
      *>       INPUT procedure runs (the control - the mode arm is
      *>       live).
      *>   F1  absent, opened INPUT, named by the file-scoped USE: ONLY
      *>       the file procedure runs, although the INPUT one, written
      *>       first, also matches the mode.
      *> '35' is the §2023:9.1.13.6 GR5 value for OPEN INPUT of an absent
      *> non-optional file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370UH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb370uf-absent-1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "pb370uf-absent-2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-MODE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-MODE-P.
           DISPLAY "MODE-USE " ST1 " " ST2.
           EXIT PROGRAM.
       D-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-FILE-P.
           DISPLAY "FILE-USE " ST1.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "--" TO ST1
           OPEN INPUT F2
           DISPLAY "NOT REACHED"
           EXIT PROGRAM.
       END PROGRAM PB370UH.
      *>--- test
      *> id: 1985-GR-VIII_4_8_4-7
      *> rules: [1985-GR-VIII.4.8.4-7]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.4 GR7 (THE USE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RELFIL ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  RELFIL
           LABEL RECORDS ARE STANDARD.
       01  RF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RF-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RELFIL.
       RF-ERR-PARA.
           DISPLAY "IN USE " WS-FS.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RELFIL.
           CLOSE RELFIL.
           OPEN INPUT RELFIL.
           READ RELFIL.
           DISPLAY "AFTER READ " WS-FS.
           CLOSE RELFIL.
           EXIT PROGRAM.
       END PROGRAM USEREL.
      *>--- test
      *> id: g85_bf27_05
      *> rules: [1985-SR-VIII.4.8.3-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.3 SR4 - "The words ERROR and EXCEPTION are
      *> synonymous and may be used interchangeably." Two relative files
      *> in random access mode, declared alike and driven alike; one
      *> declarative is spelled ERROR, the other EXCEPTION.
      *> DERIVATION.
      *>  Each file holds record 1 only. A format 2 READ of record 1
      *>  succeeds (VIII.4.5.4 GR15). A format 2 READ of record 5 with
      *>  no INVALID KEY phrase finds no record: VIII.1.3.4 "I-O Status
      *>  = 23" (randomly access a record that does not exist), and
      *>  VIII.1.3.5 GR3 executes the file's USE procedure, which shows
      *>  HANDLER-VIA-...=23. Status 23 is not critical (only 3x, 4x
      *>  and some 9x are), so VIII.4.8.4 GR6 returns control to the
      *>  statement after the READ: AFTER-...=23. The two legs are
      *>  identical but for the tag.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2705.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "g85bf2705a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "g85bf2705b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX VALUE "??".
       01  ST2 PIC XX VALUE "??".
       01  K1 PIC 9(4) VALUE 0.
       01  K2 PIC 9(4) VALUE 0.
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
           MOVE 1 TO K1.
           MOVE "AAAA" TO R1.
           WRITE R1.
           MOVE 1 TO K2.
           MOVE "BBBB" TO R2.
           WRITE R2.
           CLOSE F1 F2.
       P-READ.
           OPEN INPUT F1 F2.
           MOVE 1 TO K1.
           READ F1.
           DISPLAY "F1-REC=" R1.
           MOVE 5 TO K1.
           READ F1.
           DISPLAY "AFTER-F1=" ST1.
           MOVE 1 TO K2.
           READ F2.
           DISPLAY "F2-REC=" R2.
           MOVE 5 TO K2.
           READ F2.
           DISPLAY "AFTER-F2=" ST2.
           CLOSE F1 F2.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM G85BF2705.
      *>--- test
      *> id: g85_bf28_02
      *> rules: [1985-SR-VIII.4.8.3-5, 1985-SR-VIII.4.8.3-6, 1985-GR-VIII.4.8.4-4]
      *> accept: [85]
      *>---
      *> §1985:VIII.4.8.3 SR5 - mixed organization in one USE
      *> §1985:VIII.4.8.3 SR6 - each mode phrase once in DECLARATIVES
      *> §1985:VIII.4.8.4 GR4 - an explicit file-name excludes other USEs
      * SR5: the explicit USE names RL-A (relative, sequential access)
      *   and IX-B (indexed, random); the INPUT USE serves SQ-C
      *   (sequential) and RL-D (relative, random). Fails if the mix is
      *   refused or a handler misses one of its files.
      * SR6: INPUT, OUTPUT, I-O and EXTEND are each specified once;
      *   accepted, and each mode USE fires (steps 3-7, COUNTS line).
      *   Step 6 is a relative random WRITE of a duplicate key: status
      *   22 (VIII.1.3.4).
      * GR4: RL-A is opened INPUT and IX-B opened I-O while INPUT and
      *   I-O USEs exist; only USE-FILES may run for them (step 1 RL-A
      *   READ at end 10, step 2 IX-B random READ of a missing key 23).
      * STEPS 3-7: each mode-scoped USE fires once for a file it serves
      *   and that no explicit USE names (GR5 b-e). Statuses: sequential
      *   READ at end 10 (VII.1.3.5); random READ of a missing key 23;
      *   indexed sequential WRITE out of key order in output or extend
      *   mode 21 (IX.4.9.4 GR17a, IX.1.3.4). Each is 1x/2x, NOT
      *   critical (VII.1.3.5: critical values are 'any that begin with
      *   the digit 3 or 4'), so by GR6 control returns to the statement
      *   after the failing one and its DISPLAY line follows the
      *   handler's line.
      * §1985:VIII.4.8.4 GR6: a non-critical status returns control to
      *   the next statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2802.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RL-A ASSIGN TO "bf2802a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-A.
           SELECT IX-B ASSIGN TO "bf2802b.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS KY-B
               FILE STATUS IS ST-B.
           SELECT SQ-C ASSIGN TO "bf2802c.dat"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-C.
           SELECT RL-D ASSIGN TO "bf2802d.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK-D
               FILE STATUS IS ST-D.
           SELECT RL-E ASSIGN TO "bf2802e.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST-E.
           SELECT RL-F ASSIGN TO "bf2802f.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK-F
               FILE STATUS IS ST-F.
           SELECT IX-G ASSIGN TO "bf2802g.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS KY-G
               FILE STATUS IS ST-G.
       DATA DIVISION.
       FILE SECTION.
       FD  RL-A.
       01  RC-A PIC X(8).
       FD  IX-B.
       01  RC-B.
           05 KY-B PIC X(4).
           05 DT-B PIC X(4).
       FD  SQ-C.
       01  RC-C PIC X(8).
       FD  RL-D.
       01  RC-D PIC X(8).
       FD  RL-E.
       01  RC-E PIC X(8).
       FD  RL-F.
       01  RC-F PIC X(8).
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
       01  RK-D PIC 9(4).
       01  RK-F PIC 9(4).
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
           USE AFTER STANDARD ERROR PROCEDURE ON RL-A IX-B.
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
           OPEN OUTPUT RL-A.
           MOVE "A-REC-01" TO RC-A.
           WRITE RC-A.
           CLOSE RL-A.
           OPEN OUTPUT IX-B.
           MOVE "0001B-01" TO RC-B.
           WRITE RC-B.
           CLOSE IX-B.
           OPEN OUTPUT SQ-C.
           MOVE "C-REC-01" TO RC-C.
           WRITE RC-C.
           CLOSE SQ-C.
           OPEN OUTPUT RL-D.
           MOVE 1 TO RK-D.
           MOVE "D-REC-01" TO RC-D.
           WRITE RC-D.
           CLOSE RL-D.
           OPEN OUTPUT RL-E.
           MOVE "E-REC-01" TO RC-E.
           WRITE RC-E.
           CLOSE RL-E.
           OPEN OUTPUT IX-G.
           MOVE "0005G-01" TO RC-G.
           WRITE RC-G.
           CLOSE IX-G.
           DISPLAY "SETUP " ST-A ST-B ST-C ST-D ST-E ST-G.
       STEP-1.
           MOVE 1 TO WS-STEP.
           OPEN INPUT RL-A.
           READ RL-A.
           READ RL-A.
           DISPLAY "STEP 1 RL-A STATUS " ST-A.
           CLOSE RL-A.
       STEP-2.
           MOVE 2 TO WS-STEP.
           OPEN I-O IX-B.
           MOVE "0009" TO KY-B.
           READ IX-B.
           DISPLAY "STEP 2 IX-B STATUS " ST-B.
           CLOSE IX-B.
       STEP-3.
           MOVE 3 TO WS-STEP.
           OPEN INPUT SQ-C.
           READ SQ-C.
           READ SQ-C.
           DISPLAY "STEP 3 SQ-C STATUS " ST-C.
           CLOSE SQ-C.
       STEP-4.
           MOVE 4 TO WS-STEP.
           OPEN INPUT RL-D.
           MOVE 9 TO RK-D.
           READ RL-D.
           DISPLAY "STEP 4 RL-D STATUS " ST-D.
           CLOSE RL-D.
       STEP-5.
           MOVE 5 TO WS-STEP.
           OPEN I-O RL-E.
           READ RL-E.
           READ RL-E.
           DISPLAY "STEP 5 RL-E STATUS " ST-E.
           CLOSE RL-E.
       STEP-6.
           MOVE 6 TO WS-STEP.
           OPEN OUTPUT RL-F.
           MOVE 3 TO RK-F.
           MOVE "F-REC-01" TO RC-F.
           WRITE RC-F.
           MOVE "F-REC-02" TO RC-F.
           WRITE RC-F.
           DISPLAY "STEP 6 RL-F STATUS " ST-F.
           CLOSE RL-F.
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
       END PROGRAM G85BF2802.
