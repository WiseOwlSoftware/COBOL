      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XVI_3_3_3-p2
      *> rules: [1985-SR-XVI.3.3.3-p2]
      *> accept: [85]
      *>---
      *> §1985:XVI.3.3.3 p2 (RESTRICTIONS ON PROGRAM FLOW). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p14b: MERGE in independent SECTION 60 with its OUTPUT
      * PROCEDURE in the same independent segment 60 (1985 XVI.3.3.3
      * p2, L2 item 2). Expect: O60 AAAA, BBBB, CCCC, DONE.
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P14B.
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
       MRG-SEC SECTION 60.
       MRG-1.
           MERGE SD-FILE ON ASCENDING KEY SD-KEY
               USING IN1 IN2
               OUTPUT PROCEDURE IS O60.
           DISPLAY "DONE".
           EXIT PROGRAM.
       FIX-SEC SECTION 20.
       FIX-1.
           DISPLAY "NOT RUN".
       O60 SECTION 60.
       OUT-1.
           RETURN SD-FILE AT END GO TO OUT-X.
           DISPLAY "O60 " SD-KEY.
           GO TO OUT-1.
       OUT-X.
           EXIT.
       END PROGRAM S19P14B.
      *>--- test
      *> id: 1985-SR-XVI_3_3_4-1
      *> rules: [1985-SR-XVI.3.3.4-1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.4 SR1 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR.
           02 K PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
       O SECTION 30.
       O-1.
           RETURN S AT END GO TO O-9.
           DISPLAY K.
           GO TO O-1.
       O-9.
           EXIT.
       IA SECTION 10.
       IA-1.
           MOVE "B" TO K.
           RELEASE SR.
       IB SECTION 60.
       IB-1.
           MOVE "A" TO K.
           RELEASE SR.
      *>--- test
      *> id: 1985-SR-XVI_3_3_4-2
      *> rules: [1985-SR-XVI.3.3.4-2]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.4 SR2 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 15 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR.
           02 K PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
       O SECTION 60.
       O-1.
           RETURN S AT END GO TO O-9.
           DISPLAY K.
           GO TO O-1.
       O-9.
           EXIT.
       IA SECTION 60.
       IA-1.
           MOVE "B" TO K.
           RELEASE SR.
       IB SECTION 70.
       IB-1.
           MOVE "A" TO K.
           RELEASE SR.
      *>--- test
      *> id: 1985-SR-XVI_3_3_4-L2_1
      *> rules: [1985-SR-XVI.3.3.4-L2.1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.4 SRL2.1 (RESTRICTIONS ON PROGRAM FLOW). A
      *> refusal: the rule forbids line 33 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6877 there; a compiler that
      *> accepts it fails. Placed from written and run by the
      *> confirmation pass (the redraft of a WEAK or WRONG record, whose
      *> filed defect was fixed; re-run to MATCH with its expectation
      *> unchanged, witnesses-85g) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR.
           02 K PIC X.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO X-1.
       O SECTION 30.
       O-1.
           RETURN S AT END GO TO O-9.
           DISPLAY K.
           GO TO O-1.
       O-9.
           EXIT.
       IA SECTION 10.
       IA-1.
           MOVE "B" TO K.
           RELEASE SR.
       IB SECTION 70.
       IB-1.
           MOVE "A" TO K.
           RELEASE SR.
       X-SEC SECTION 60.
       X-1.
           SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XVI_3_3_4-L2_2
      *> rules: [1985-SR-XVI.3.3.4-L2.2]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.4 SRL2.2 (RESTRICTIONS ON PROGRAM FLOW). A
      *> refusal: the rule forbids line 15 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6877 there; a compiler that
      *> accepts it fails. Placed from written and run by the
      *> confirmation pass (the redraft of a WEAK or WRONG record, whose
      *> filed defect was fixed; re-run to MATCH with its expectation
      *> unchanged, witnesses-85g) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGSRT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  S.
       01  SR.
           02 K PIC X.
       PROCEDURE DIVISION.
       X-SEC SECTION 60.
       X-1.
           SORT S ASCENDING K INPUT PROCEDURE IA THRU IB
               OUTPUT PROCEDURE O.
           STOP RUN.
       O SECTION 60.
       O-1.
           RETURN S AT END GO TO O-9.
           DISPLAY K.
           GO TO O-1.
       O-9.
           EXIT.
       IA SECTION 60.
       IA-1.
           MOVE "B" TO K.
           RELEASE SR.
       IB SECTION 70.
       IB-1.
           MOVE "A" TO K.
           RELEASE SR.
