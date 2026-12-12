      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XVI_3_3_1-p2
      *> rules: [1985-GR-XVI.3.3.1-p2]
      *> accept: [85]
      *>---
      *> §1985:XVI.3.3.1 p2 (RESTRICTIONS ON PROGRAM FLOW). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p10: other uses of ALTER are valid and performed (1985
      * XVI.3.3.1 p2): SEGMENT-LIMIT IS 10; SECTION 0 alters a GO TO
      * in fixed overlayable SECTION 20; independent SECTION 60
      * alters a GO TO in fixed permanent SECTION 5 and one in fixed
      * overlayable SECTION 20. Expect: O-ALT1 P-ALT O-ALT2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P10.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X.
       OBJECT-COMPUTER. X SEGMENT-LIMIT IS 10.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           ALTER OS TO PROCEED TO OA1.
           PERFORM OVL-SEC.
           PERFORM IND-SEC.
           PERFORM PERM-SEC.
           PERFORM OVL-SEC.
           EXIT PROGRAM.
       PERM-SEC SECTION 5.
       PS.
           GO TO PN.
       PN.
           DISPLAY "P-INIT".
           GO TO PX.
       PA.
           DISPLAY "P-ALT".
       PX.
           EXIT.
       OVL-SEC SECTION 20.
       OS.
           GO TO ON1.
       ON1.
           DISPLAY "O-INIT".
           GO TO OX.
       OA1.
           DISPLAY "O-ALT1".
           GO TO OX.
       OA2.
           DISPLAY "O-ALT2".
       OX.
           EXIT.
       IND-SEC SECTION 60.
       I-1.
           ALTER PS TO PROCEED TO PA.
           ALTER OS TO PROCEED TO OA2.
       END PROGRAM S19P10.
      *>--- test
      *> id: 1985-SR-XVI_3_3_1-p1
      *> rules: [1985-SR-XVI.3.3.1-p1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.1 p1 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p09: an ALTER in SECTION 0 of a GO TO in SECTION 60
      * (1985 XVI.3.3.1 p1: must not). Control: s19_p09_alter_ok.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P09B.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           ALTER SW TO PROCEED TO I-ALT.
           PERFORM IND-SEC.
           STOP RUN.
       IND-SEC SECTION 60.
       I-0.
           DISPLAY "I-0".
       SW.
           GO TO I-NORM.
       I-NORM.
           DISPLAY "NORMAL".
           GO TO I-X.
       I-ALT.
           DISPLAY "ALTERED".
       I-X.
           EXIT.
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-1
      *> rules: [1985-SR-XVI.3.3.2-1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.2 SR1 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPRF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 10.
       MAIN-PARA.
           PERFORM WORK-SEC THRU WORK2-SEC.
           DISPLAY "DONE".
           STOP RUN.
       WORK-SEC SECTION 20.
       W1.
           DISPLAY "W1".
       WORK2-SEC SECTION 60.
       W2.
           DISPLAY "W2".
      *>--- test
      *> id: pb5442-unreached-section-s2
      *> rules: [1985-SR-XVI.3.3.2-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5442 - the range of a PERFORM "includes all statements
      *> that are executed as the result of a transfer of control by
      *> CALL, EXIT, GO TO, and PERFORM statements in the range"
      *> (§1985:VI.6.21.4 GR11; cite.py OK). A-1 goes to C-1 over B-SEC,
      *> so no execution of PERFORM A-SEC THRU C-SEC reaches B-SEC: the
      *> executed range is A and C only. It used to be refused COBOL6877,
      *> the physical span asked. Output: A, C, DONE.
      *> S2: from segment 5; A and C in 10, B in independent 60.
      *> SR1: "Sections and/or paragraphs wholly contained in one or more non-independent segments."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. s2.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM X-SEC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       X-SEC SECTION 05.
       X-1.
           PERFORM A-SEC THRU C-SEC.
       X-2.
           EXIT.
       A-SEC SECTION 10.
       A-1. DISPLAY "A".
           GO TO C-1.
       B-SEC SECTION 60.
       B-1. DISPLAY "B".
       C-SEC SECTION 10.
       C-1. DISPLAY "C".
       END PROGRAM s2.
      *>--- test
      *> id: pb6007-detour-out-of-the-named-procedures-s1
      *> rules: [1985-SR-XVI.3.3.2-1]
      *> accept: [85]
      *>---
      *> kb/Work PB6007 - the accepting control of
      *> pb6007-perform-reach-out-and-back-85. PERFORM A-SEC THRU C-SEC
      *> names A-SEC and C-SEC (independent segment 60) over B-SEC
      *> (segment 10). A-1 goes to D-1, outside the named procedures
      *> and in segment 60 too, which goes to C-1: the walk follows the
      *> path out and back, and no path reaches B-SEC (A-1 and D-1 each
      *> end in a GO TO), so the executed range lies wholly in segment
      *> 60 (§1985:XVI.3.3.2 SR1). Output: A, D, C, DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6007S1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM A-SEC THRU C-SEC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       A-SEC SECTION 60.
       A-1.
           DISPLAY "A".
           GO TO D-1.
       B-SEC SECTION 10.
       B-1.
           DISPLAY "B".
       C-SEC SECTION 60.
       C-1.
           DISPLAY "C".
       D-SEC SECTION 60.
       D-1.
           DISPLAY "D".
           GO TO C-1.
       END PROGRAM PB6007S1.
      *>--- test
      *> id: pb6007-perform-reach-out-and-back-85
      *> rules: [1985-SR-XVI.3.3.2-1]
      *> portable: unverified
      *>---
      *> kb/Work PB6007 - PERFORM O30 THRU O60 from segment 10 names
      *> O30 (segment 30) and O60 (independent segment 60). O30-1 goes
      *> to O20-1, outside the named procedures, which goes back to
      *> O30-X, and O30-X falls into O60: the range "includes all
      *> statements that are executed as the result of a transfer of
      *> control by CALL, EXIT, GO TO, and PERFORM statements in the
      *> range of the PERFORM statement" (§1985:VI.6.21.4 GR11), so it
      *> holds O30 and O60, neither wholly non-independent nor wholly
      *> one independent segment (§1985:XVI.3.3.2). Refused COBOL6877;
      *> it was accepted while the walk dropped the path that leaves
      *> the named procedures and comes back.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6007PR.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO MRG-1.
       MRG-SEC SECTION 10.
       MRG-1.
           PERFORM O30 THRU O60.
           DISPLAY "DONE".
           STOP RUN.
       O20 SECTION 20.
       O20-1.
           DISPLAY "O20".
           GO TO O30-X.
       O30 SECTION 30.
       O30-1.
           GO TO O20-1.
       O30-X.
           DISPLAY "O30-X".
       O60 SECTION 60.
       O60-1.
           DISPLAY "O60".
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-2
      *> rules: [1985-SR-XVI.3.3.2-2]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.2 SR2 (RESTRICTIONS ON PROGRAM FLOW). A refusal:
      *> the rule forbids line 8 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL6877 there; a compiler that accepts
      *> it fails. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPRF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM A-SEC THRU B-SEC.
           DISPLAY "DONE".
           STOP RUN.
       A-SEC SECTION 60.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 70.
       B-1.
           DISPLAY "B".
      *>--- test
      *> id: pb5442-reached-section-refused-85
      *> rules: [1985-SR-XVI.3.3.2-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5442 - the control of pb5442-unreached-section-s1:
      *> A-1 goes to B-1, so the executed range of PERFORM A-SEC THRU
      *> C-SEC holds B-SEC (segment 10) beside A-SEC and C-SEC
      *> (independent segment 60): neither wholly non-independent
      *> (§1985:XVI.3.3.2 SR1) nor wholly one independent segment
      *> (SR2). Refused COBOL6877.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5442RR.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM A-SEC THRU C-SEC.
           DISPLAY "DONE".
           STOP RUN.
       A-SEC SECTION 60.
       A-1. DISPLAY "A".
           GO TO B-1.
       B-SEC SECTION 10.
       B-1. DISPLAY "B".
       C-SEC SECTION 60.
       C-1. DISPLAY "C".
      *>--- test
      *> id: pb5442-unreached-section-s1
      *> rules: [1985-SR-XVI.3.3.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5442 - the range of a PERFORM "includes all statements
      *> that are executed as the result of a transfer of control by
      *> CALL, EXIT, GO TO, and PERFORM statements in the range"
      *> (§1985:VI.6.21.4 GR11; cite.py OK). A-1 goes to C-1 over B-SEC,
      *> so no execution of PERFORM A-SEC THRU C-SEC reaches B-SEC: the
      *> executed range is A and C only. It used to be refused COBOL6877,
      *> the physical span asked. Output: A, C, DONE.
      *> S1: from segment 0; A and C in independent segment 60, B in 10.
      *> SR2: "Sections and/or paragraphs wholly contained in a single independent segment."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5442S1.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM A-SEC THRU C-SEC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       A-SEC SECTION 60.
       A-1. DISPLAY "A".
           GO TO C-1.
       B-SEC SECTION 10.
       B-1. DISPLAY "B".
       C-SEC SECTION 60.
       C-1. DISPLAY "C".
       END PROGRAM PB5442S1.
      *>--- test
      *> id: pb5442-unreached-section-s5
      *> rules: [1985-SR-XVI.3.3.2-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5442 - the range of a PERFORM "includes all statements
      *> that are executed as the result of a transfer of control by
      *> CALL, EXIT, GO TO, and PERFORM statements in the range"
      *> (§1985:VI.6.21.4 GR11; cite.py OK). A-1 goes to C-1 over B-SEC,
      *> so no execution of PERFORM A-SEC THRU C-SEC reaches B-SEC: the
      *> executed range is A and C only. It used to be refused COBOL6877,
      *> the physical span asked. Output: A, C, DONE.
      *> S5: from segment 5; A and C in independent 60, B in 10.
      *> SR2: wholly in a single independent segment.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. s5.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM X-SEC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       X-SEC SECTION 05.
       X-1.
           PERFORM A-SEC THRU C-SEC.
       X-2.
           EXIT.
       A-SEC SECTION 60.
       A-1. DISPLAY "A".
           GO TO C-1.
       B-SEC SECTION 10.
       B-1. DISPLAY "B".
       C-SEC SECTION 60.
       C-1. DISPLAY "C".
       END PROGRAM s5.
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-L2_1
      *> rules: [1985-SR-XVI.3.3.2-L2.1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.2 SRL2.1 (RESTRICTIONS ON PROGRAM FLOW). A
      *> refusal: the rule forbids line 17 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6877 there; a compiler that
      *> accepts it fails. Placed from written and run by the
      *> confirmation pass (the redraft of a WEAK or WRONG record, whose
      *> filed defect was fixed; re-run to MATCH with its expectation
      *> unchanged, witnesses-85g) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGPRF.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           GO TO I-1.
       A-SEC SECTION 10.
       A-1.
           DISPLAY "A".
       B-SEC SECTION 70.
       B-1.
           DISPLAY "B".
       IND-SEC SECTION 60.
       I-1.
           PERFORM A-SEC THRU B-SEC.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5442-unreached-section-s4
      *> rules: [1985-SR-XVI.3.3.2-L2.1]
      *> accept: [85]
      *>---
      *> kb/Work PB5442 - the range of a PERFORM "includes all statements
      *> that are executed as the result of a transfer of control by
      *> CALL, EXIT, GO TO, and PERFORM statements in the range"
      *> (§1985:VI.6.21.4 GR11; cite.py OK). A-1 goes to C-1 over B-SEC,
      *> so no execution of PERFORM A-SEC THRU C-SEC reaches B-SEC: the
      *> executed range is A and C only. It used to be refused COBOL6877,
      *> the physical span asked. Output: A, C, DONE.
      *> S4: from independent segment 70; A and C in 10, B in 70.
      *> SR L2.1: wholly in one or more non-independent segments.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. s4.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM X-SEC.
           DISPLAY "DONE".
           EXIT PROGRAM.
       X-SEC SECTION 70.
       X-1.
           PERFORM A-SEC THRU C-SEC.
       X-2.
           EXIT.
       A-SEC SECTION 10.
       A-1. DISPLAY "A".
           GO TO C-1.
       B-SEC SECTION 70.
       B-1. DISPLAY "B".
       C-SEC SECTION 10.
       C-1. DISPLAY "C".
       END PROGRAM s4.
