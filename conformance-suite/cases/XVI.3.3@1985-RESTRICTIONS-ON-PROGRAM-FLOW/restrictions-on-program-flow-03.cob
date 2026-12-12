      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-p2
      *> rules: [1985-SR-XVI.3.3.2-p2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.2 p2 (RESTRICTIONS ON PROGRAM FLOW). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p12: a PERFORM in an independent segment (1985 XVI.3.3.2
      * p2): its range may be non-independent sections (S20 THRU
      * S30) or sections of its own independent segment (S60B), and
      * in addition a declarative section its execution causes.
      * Expect: S20 S30 S60B USE S60B-END DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOFILE ASSIGN TO "S19NOFILE"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NOFILE.
       01  NOREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NOFILE.
       ERR-1.
           DISPLAY "USE".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-1.
           GO TO S60A-1.
       S20 SECTION 20.
       S20-1.
           DISPLAY "S20".
       S30 SECTION 30.
       S30-1.
           DISPLAY "S30".
       S60A SECTION 60.
       S60A-1.
           PERFORM S20 THRU S30.
           PERFORM S60B.
           DISPLAY "DONE".
           EXIT PROGRAM.
       S60B SECTION 60.
       S60B-1.
           DISPLAY "S60B".
           OPEN INPUT NOFILE.
           DISPLAY "S60B-END".
       END PROGRAM S19P12.
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-p2-use-85
      *> rules: [1985-SR-XVI.3.3.2-p2]
      *> accept: [85]
      *> main: yes
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.3.4 GR26: "Any applicable USE AFTER EXCEPTION
      *> procedure is executed"
      *> Sections of one priority number are performed in the fixed
      *> and independent segments; the declarative is executed for
      *> the failed OPEN of the absent file made from the last of
      *> them, and ends the run.
      *> Sibling of the withdrawn 1985-SR-XVI_3_3_2-p2 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P12U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOFILE ASSIGN TO "S19NOFILE"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  NOFILE.
       01  NOREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON NOFILE.
       ERR-1.
           DISPLAY "USE".
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-1.
           GO TO S60A-1.
       S20 SECTION 20.
       S20-1.
           DISPLAY "S20".
       S30 SECTION 30.
       S30-1.
           DISPLAY "S30".
       S60A SECTION 60.
       S60A-1.
           PERFORM S20 THRU S30.
           PERFORM S60B.
           DISPLAY "DONE".
           STOP RUN.
       S60B SECTION 60.
       S60B-1.
           DISPLAY "S60B".
           OPEN INPUT NOFILE.
           DISPLAY "UNREACHED".
      *>--- test
      *> id: 1985-SR-XVI_3_3_3-1
      *> rules: [1985-SR-XVI.3.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.3 SR1 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 31 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGMRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO MRGIN1.
           SELECT F2 ASSIGN TO MRGIN2.
           SELECT M ASSIGN TO MRGWK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       SD  M.
       01  MR.
           02 K PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT F1.
           MOVE "A" TO R1.
           WRITE R1.
           MOVE "C" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B" TO R2.
           WRITE R2.
           CLOSE F2.
           MERGE M ASCENDING K USING F1 F2 OUTPUT PROCEDURE OA THRU OB.
           STOP RUN.
       OA SECTION 10.
       OA-1.
           RETURN M AT END GO TO OB-1.
           DISPLAY K.
           GO TO OA-1.
       OB SECTION 60.
       OB-1.
           DISPLAY "END".
      *>--- test
      *> id: pb6007-merge-output-reach-out-and-back-85
      *> rules: [1985-SR-XVI.3.3.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6007 - the MERGE twin of
      *> pb6007-perform-reach-out-and-back-85. OUTPUT PROCEDURE O30
      *> THRU O70 from segment 10 names O30 (segment 30) and O70
      *> (independent segment 70); O30-1 goes to O20-1, outside the
      *> named procedures, which goes back to O30-X, and O30-X falls
      *> into O70. The procedures execution reaches lie neither
      *> totally within non-independent segments nor wholly in one
      *> independent segment (§1985:XVI.3.3.3). Refused COBOL6877.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6007MR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P6007MI1".
           SELECT IN2 ASSIGN TO "P6007MI2".
           SELECT SD-FILE ASSIGN TO "P6007MW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       SD  SD-FILE.
       01  SD-REC.
           05 SD-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO MRG-1.
       MRG-SEC SECTION 10.
       MRG-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS O30 THRU O70.
           STOP RUN.
       O20 SECTION 20.
       O20-1.
           GO TO O30-X.
       O30 SECTION 30.
       O30-1.
           GO TO O20-1.
       O30-X.
           DISPLAY "O30-X".
       O70 SECTION 70.
       OUT-1.
           RETURN SD-FILE AT END GO TO OUT-X.
           GO TO OUT-1.
       OUT-X.
           EXIT.
      *>--- test
      *> id: 1985-SR-XVI_3_3_3-2
      *> rules: [1985-SR-XVI.3.3.3-2]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.3 SR2 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 27 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEGMRG.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT IN1 ASSIGN TO "IN1".
000700     SELECT IN2 ASSIGN TO "IN2".
000800     SELECT SD-FILE ASSIGN TO "SDWORK".
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  IN1.
001200 01  IN1-REC PIC X(10).
001300 FD  IN2.
001400 01  IN2-REC PIC X(10).
001500 SD  SD-FILE.
001600 01  SD-REC.
001700     05 SD-KEY PIC X(10).
001800 PROCEDURE DIVISION.
001900 P0 SECTION.
002000 P0-A.
002100     PERFORM MRG-SEC.
002200     STOP RUN.
002300 MRG-SEC SECTION 60.
002400 MRG-A.
002500     MERGE SD-FILE ON ASCENDING KEY SD-KEY
002600         USING IN1 IN2
002700         OUTPUT PROCEDURE IS OUT-SEC.
002800 OUT-SEC SECTION 70.
002900 OUT-A.
003000     RETURN SD-FILE AT END GO TO OUT-X.
003100     GO TO OUT-A.
003200 OUT-X.
003300     EXIT.
      *>--- test
      *> id: 1985-SR-XVI_3_3_3-L2_1
      *> rules: [1985-SR-XVI.3.3.3-L2.1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.3 SRL2.1 (RESTRICTIONS ON PROGRAM FLOW). A
      *> refusal: the rule forbids line 42 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6877 there; a compiler that
      *> accepts it fails. Placed from written and run by the
      *> confirmation pass (the redraft of a WEAK or WRONG record, whose
      *> filed defect was fixed; re-run to MATCH with its expectation
      *> unchanged, witnesses-85g) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGMRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO MRGIN1.
           SELECT F2 ASSIGN TO MRGIN2.
           SELECT M ASSIGN TO MRGWK.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       FD  F2.
       01  R2 PIC X.
       SD  M.
       01  MR.
           02 K PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT F1.
           MOVE "A" TO R1.
           WRITE R1.
           MOVE "C" TO R1.
           WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "B" TO R2.
           WRITE R2.
           CLOSE F2.
           GO TO X-1.
       OA SECTION 10.
       OA-1.
           RETURN M AT END GO TO OB-1.
           DISPLAY K.
           GO TO OA-1.
       OB SECTION 70.
       OB-1.
           DISPLAY "END".
       X-SEC SECTION 60.
       X-1.
           MERGE M ASCENDING K USING F1 F2 OUTPUT PROCEDURE OA THRU OB.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XVI_3_3_3-L2_2
      *> rules: [1985-SR-XVI.3.3.3-L2.2]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.3 SRL2.2 (RESTRICTIONS ON PROGRAM FLOW). A
      *> refusal: the rule forbids line 23 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6877 there; a compiler that
      *> accepts it fails. Placed from written and run by the 1985 draft
      *> triage (witnesses-85k): a draft that still mismatched in
      *> rerun-85g, corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGMRG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "IN1".
           SELECT IN2 ASSIGN TO "IN2".
           SELECT SW ASSIGN TO "SW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(10).
       FD  IN2.
       01  IN2-REC PIC X(10).
       SD  SW.
       01  SW-REC.
           05  SW-KEY PIC X(10).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 50.
       M-1.
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS OUT-SEC.
           STOP RUN.
       OUT-SEC SECTION 60.
       O-1.
           RETURN SW AT END GO TO O-9.
           GO TO O-1.
       O-9.
           EXIT.
      *>--- test
      *> id: 1985-SR-XVI_3_3_3-p1
      *> rules: [1985-SR-XVI.3.3.3-p1]
      *> accept: [85]
      *>---
      *> §1985:XVI.3.3.3 p1 (RESTRICTIONS ON PROGRAM FLOW). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p13a: MERGE in non-independent SECTION 10 with its
      * OUTPUT PROCEDURE wholly in a single independent segment, 70
      * (1985 XVI.3.3.3 p1, SR2). Expect: O70 AAAA, BBBB, CCCC, DONE.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P13A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "S19MIN1".
           SELECT IN2 ASSIGN TO "S19MIN2".
           SELECT SD-FILE ASSIGN TO "S19MWORK".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       SD  SD-FILE.
       01  SD-REC.
           05 SD-KEY PIC X(4).
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           OPEN OUTPUT IN1 IN2.
           MOVE "AAAA" TO IN1-REC. WRITE IN1-REC.
           MOVE "CCCC" TO IN1-REC. WRITE IN1-REC.
           MOVE "BBBB" TO IN2-REC. WRITE IN2-REC.
           CLOSE IN1 IN2.
           GO TO MRG-1.
       MRG-SEC SECTION 10.
       MRG-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS O70.
           DISPLAY "DONE".
           EXIT PROGRAM.
       FIX-SEC SECTION 20.
       FIX-1.
           DISPLAY "NOT RUN".
       O70 SECTION 70.
       OUT-1.
           RETURN SD-FILE AT END GO TO OUT-X.
           DISPLAY "O70 " SD-KEY.
           GO TO OUT-1.
       OUT-X.
           EXIT.
       END PROGRAM S19P13A.
