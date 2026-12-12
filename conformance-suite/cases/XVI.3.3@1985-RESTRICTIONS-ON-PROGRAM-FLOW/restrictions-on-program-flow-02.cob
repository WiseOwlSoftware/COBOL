      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-L2_2
      *> rules: [1985-SR-XVI.3.3.2-L2.2]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.2 SRL2.2 (RESTRICTIONS ON PROGRAM FLOW). A
      *> refusal: the rule forbids line 12 of the program below, and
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
           GO TO A-1.
       IND-A SECTION 50.
       A-1.
           DISPLAY "IN A".
           PERFORM IND-B.
           DISPLAY "BACK IN A".
           STOP RUN.
       IND-B SECTION 60.
       B-1.
           DISPLAY "IN B".
      *>--- test
      *> id: pb5442-unreached-section-s3
      *> rules: [1985-SR-XVI.3.3.2-L2.2]
      *> accept: [85]
      *>---
      *> kb/Work PB5442 - the range of a PERFORM "includes all statements
      *> that are executed as the result of a transfer of control by
      *> CALL, EXIT, GO TO, and PERFORM statements in the range"
      *> (§1985:VI.6.21.4 GR11; cite.py OK). A-1 goes to C-1 over B-SEC,
      *> so no execution of PERFORM A-SEC THRU C-SEC reaches B-SEC: the
      *> executed range is A and C only. It used to be refused COBOL6877,
      *> the physical span asked. Output: A, C, DONE.
      *> S3: from independent segment 70; A and C in 70, B in 10.
      *> SR L2.2: wholly in the same independent segment as the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. s3.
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
       A-SEC SECTION 70.
       A-1. DISPLAY "A".
           GO TO C-1.
       B-SEC SECTION 10.
       B-1. DISPLAY "B".
       C-SEC SECTION 70.
       C-1. DISPLAY "C".
       END PROGRAM s3.
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-p1
      *> rules: [1985-SR-XVI.3.3.2-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.3.2 p1 (RESTRICTIONS ON PROGRAM FLOW). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p11: a PERFORM in a non-independent section (1985
      * XVI.3.3.2 p1, SR2): its range may be sections wholly in one
      * or more non-independent segments (S20 THRU S30), or wholly in
      * a single independent segment (S60), and in addition any
      * declarative section its execution causes (the USE AFTER
      * ERROR section run by the failed OPEN inside S60).
      * Expect: S20 S30 S60 USE S60-END DONE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P11.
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
           PERFORM S20 THRU S30.
           PERFORM S60.
           DISPLAY "DONE".
           EXIT PROGRAM.
       S20 SECTION 20.
       S20-1.
           DISPLAY "S20".
       S30 SECTION 30.
       S30-1.
           DISPLAY "S30".
       S60 SECTION 60.
       S60-1.
           DISPLAY "S60".
           OPEN INPUT NOFILE.
           DISPLAY "S60-END".
       END PROGRAM S19P11.
      *>--- test
      *> id: 1985-SR-XVI_3_3_2-p1-use-85
      *> rules: [1985-SR-XVI.3.3.2-p1]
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
      *> Sibling of the withdrawn 1985-SR-XVI_3_3_2-p1 (kb/Work
      *> PB6880, PB6883, PB6888): the critical I-O status is
      *> displayed inside a USE procedure that ends the run unit by
      *> STOP RUN, so the implementor action after a critical status
      *> (§1985:VII.1.3.5) has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P11U.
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
           PERFORM S20 THRU S30.
           PERFORM S60.
           DISPLAY "DONE".
           STOP RUN.
       S20 SECTION 20.
       S20-1.
           DISPLAY "S20".
       S30 SECTION 30.
       S30-1.
           DISPLAY "S30".
       S60 SECTION 60.
       S60-1.
           DISPLAY "S60".
           OPEN INPUT NOFILE.
           DISPLAY "UNREACHED".
