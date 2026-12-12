      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb363_before_reporting_legal_store
      *> rules: [SR-14.9.49.3-11]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.49.3 SR10/SR11 (kb/Work PB363) restrict a USE BEFORE
      *> REPORTING procedure: no GENERATE, INITIATE or TERMINATE in its
      *> paragraphs, and no alteration of a control data item. This is the
      *> LEGAL shape: the procedure stores into WS-SEQ, which is NOT a
      *> control data item (the CONTROL clause names WS-GRP).
      *> §2023:14.9.49.4 GR9 performs the procedure "on each occasion that the
      *> named report group is processed", d) "Before the processing of
      *> any LINE clauses defined for the report group and any printable
      *> items described in entries subordinate to them" - once per
      *> GENERATE DET-A, so the procedure's own DISPLAY shows 1, 2, 3 and
      *> WS-SEQ ends at 3. WS-GRP never changes, so no control break.
      *> (The report file is not read back: the LINE SEQUENTIAL
      *> organization that would read it is a COBOL-2023 introduction.)
      *> The refused shapes are conformance:negative/pb363-*.
      *> EDITION: Report Writer and USE BEFORE REPORTING are COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB363BRS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb363brs.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 WS-GRP PIC 9 VALUE 1.
       01 WS-SEQ PIC 9 VALUE 0.
       01  WS-SEQ-E PIC X.
       REPORT SECTION.
       RD R-1 CONTROL IS WS-GRP
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(4) VALUE "SEQ=".
          02 COLUMN 5 PIC 9 SOURCE IS WS-SEQ.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BR-SEC SECTION.
           USE BEFORE REPORTING DET-A.
       BR-P.
           ADD 1 TO WS-SEQ.
           MOVE WS-SEQ TO WS-SEQ-E
           DISPLAY "BEFORE-REPORTING SEQ=" WS-SEQ-E.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DET-A.
           GENERATE DET-A.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE RPT.
           MOVE WS-SEQ TO WS-SEQ-E
           DISPLAY "WS-SEQ=" WS-SEQ-E.
           EXIT PROGRAM.
       END PROGRAM PB363BRS.
      *>--- test
      *> id: pb5424-use-control-name-in-footing-legal
      *> rules: [SR-14.9.49.3-11]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5424 - 1985:XIII.3.20.3 SR5 (cite.py: OK) bars, in a control footing, a reference to a group holding a
      *> control data item, an item subordinate to one, or a redefinition or renaming of part of one; only page heading and
      *> page footing groups also bar the control data-name itself. So the USE BEFORE REPORTING procedure of a control
      *> footing may DISPLAY the control WS-KEY at every edition. TERMINATE presents the footing once, WS-KEY unchanged:
      *> "USE AAA", then "DONE".
      *> conformance:pb5424-use-group-of-control-in-footing is the refused group reference.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5424CL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5424CL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-KEY PIC XXX VALUE "AAA".
           05  WS-OTH PIC X   VALUE "O".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  CF-G TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-G.
       CF-USE-P.
           DISPLAY "USE " WS-KEY.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM PB5424CL.
      *>--- test
      *> id: pb5424-use-control-name-in-page-heading
      *> rules: [SR-14.9.49.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5424 - 1985:XIII.3.20.3 SR5, last sentence: "In page heading and page footing report groups, SOURCE clauses
      *> and USE statements must not reference control data-names." (cite.py: OK). The USE BEFORE REPORTING procedure of the
      *> page heading DISPLAYs WS-KEY, the report's control. COBOL-2002 and later carry no such rule.
      *> conformance:pb5424-use-control-name-in-page-heading-legal is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5424PH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5424PH.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  PH-G TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "HEAD".
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PH-G.
       PH-USE-P.
           DISPLAY "USE " WS-KEY.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5424-use-control-name-in-page-heading-legal
      *> rules: [SR-14.9.49.3-11]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5424 - 1985:XIII.3.20.3 SR5, last sentence: "In page heading and page footing report groups, SOURCE clauses
      *> and USE statements must not reference control data-names." (cite.py: OK). COBOL-2002 and later carry no such rule, so
      *> the USE BEFORE REPORTING procedure of the page heading may DISPLAY WS-KEY, the report's control. 2023 14.9.49.3 SR11
      *> bars only altering a control data item. The page heading is presented once, at the first GENERATE: "USE AAA", then
      *> "DONE".
      *> conformance:pb5424-use-control-name-in-page-heading is the refused side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5424PL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5424PL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  PH-G TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "HEAD".
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PH-G.
       PH-USE-P.
           DISPLAY "USE " WS-KEY.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           GOBACK.
       END PROGRAM PB5424PL.
      *>--- test
      *> id: pb5424-use-group-of-control-in-footing
      *> rules: [SR-14.9.49.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5424 - 1985:XIII.3.20.3 SR5: "In control footing, page heading, page footing, and report footing report
      *> groups, SOURCE clauses and associated USE statements must not reference any of the following: a. Group data items
      *> containing a control data item." (cite.py: OK). The USE BEFORE REPORTING procedure of the control footing DISPLAYs
      *> WS-GRP, the group holding the control WS-KEY. COBOL-2002 and later carry no such rule.
      *> conformance:pb5424-use-control-name-in-footing-legal is the control footing's legal side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5424CG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5424CG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-GRP.
           05  WS-KEY PIC XXX VALUE "AAA".
           05  WS-OTH PIC X   VALUE "O".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  CF-G TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-G.
       CF-USE-P.
           DISPLAY "USE " WS-GRP.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: pb5801-use-refmod-control-in-page-heading
      *> rules: [SR-14.9.49.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5801 review R1-1 - §1985:XIII.3.20.3 SR5, last sentence: "In
      *>   page heading and page footing report groups, SOURCE clauses and USE
      *>   statements must not reference control data-names." The page
      *>   heading's USE BEFORE REPORTING procedure DISPLAYs WS-KEY (1:1): the
      *>   statement still references the control data-name WS-KEY, through a
      *>   reference modifier. Refused at 85 (COBOL6825), as SOURCE WS-KEY (1:1)
      *>   is; a compiler that asks only of a whole item accepts it.
      *>   pb5424-use-control-name-in-page-heading is the undecorated twin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801PH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO P5801PH.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  WS-KEY PIC XXX VALUE "AAA".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  PH-G TYPE IS PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "HEAD".
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PH-G.
       PH-USE-P.
           DISPLAY "USE " WS-KEY (1:1).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5801-use-refmod-group-of-control-in-footing
      *> rules: [SR-14.9.49.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5801 review R1-1 - §1985:XIII.3.20.3 SR5: "In control
      *>   footing, page heading, page footing, and report footing report
      *>   groups, SOURCE clauses and associated USE statements must not
      *>   reference any of the following: a. Group data items containing a
      *>   control data item." The control footing's USE BEFORE REPORTING
      *>   procedure DISPLAYs WS-REC (1:2): the statement references the group
      *>   WS-REC, which contains the control WS-KEY, through a reference
      *>   modifier. Refused at 85 (COBOL6825); a compiler that asks only of a
      *>   whole item accepts it. pb5424-use-group-of-control-in-footing is the
      *>   undecorated twin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801GF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO P5801GF.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  WS-KEY PIC X VALUE "A".
           02  WS-OTHER PIC X VALUE "B".
       REPORT SECTION.
       RD  RPT CONTROL IS WS-KEY PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  CF-G TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-G.
       CF-USE-P.
           DISPLAY "USE " WS-REC (1:2).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5801_use_alias_control_in_own_footing
      *> rules: [SR-14.9.49.3-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5801 review R1-1 - the legal side. §1985:XIII.3.20.3 SR5 bars
      *>   in a control footing a group containing a control data item, an item
      *>   subordinate to one, or "a redefinition or renaming of any part of a
      *>   control data item"; only page heading and page footing groups bar the
      *>   control data-name itself. The control is RX, a level 66 entry that
      *>   renames WS-KEY (§1985:VI.5.11.4 GR2), and the footing's own USE
      *>   procedure references RX whole and RX (1:1): each references the
      *>   control data-name, not a renaming of part of it, so the program is
      *>   legal. A compiler that reads RX as the item it renames refuses it.
      *> DERIVATION. §1985:XIII.3.20.4 GR13: references to control data items
      *>   in the footing's USE procedure "are supplied with prior values".
      *>   The second GENERATE (WS-KEY 2) breaks: CF 1 1. TERMINATE: CF 2 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801AF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO P5801AF.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  WS-KEY PIC 9 VALUE 1.
       66  RX RENAMES WS-KEY.
       01  RX-E PIC X.
       REPORT SECTION.
       RD  RPT CONTROL IS RX PAGE LIMIT IS 20 LINES
           HEADING 1 FIRST DETAIL 3.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  CF-G TYPE IS CONTROL FOOTING RX LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "FOOT".
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-G.
       CF-USE-P.
           MOVE RX TO RX-E
           DISPLAY "CF " RX-E " " RX (1:1).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           MOVE 2 TO WS-KEY.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5801AF.
      *>--- test
      *> id: pb5885-read-control-record-area
      *> rules: [SR-14.9.49.3-11]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.3 SR11: "A USE BEFORE REPORTING procedure
      *> shall not alter the value of any control data item." IN-KEY,
      *> the control data item of R1, is in the record of INF, and READ
      *> makes the record available in the record area (§2023:14.9.30.4
      *> GR13), so the procedure's READ INF INTO WS-X alters IN-KEY
      *> before its INTO move, as a MOVE to IN-KEY would (kb/Work
      *> PB5885). A compiler that accepts line 40 fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5885RA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5885RA.RPT".
           SELECT INF ASSIGN TO "PB5885RA.IN".
       DATA DIVISION.
       FILE SECTION.
       FD  INF.
       01  IN-REC.
           05  IN-KEY PIC X(2).
           05  IN-AMT PIC 9(3).
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(5).
       01  WEOF  PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROL IS IN-KEY PAGE LIMIT 20.
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE IN-KEY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING DE1.
       U1-P.
           READ INF INTO WS-X AT END MOVE 1 TO WEOF.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN INPUT INF OUTPUT RPT.
           INITIATE R1.
           READ INF AT END MOVE 1 TO WEOF.
           PERFORM M-2 UNTIL WEOF = 1.
           TERMINATE R1.
           CLOSE INF RPT.
           STOP RUN.
       M-2.
           GENERATE DE1.
      *>--- test
      *> id: pb5890_corresponding_initialize_keep_control
      *> rules: [SR-14.9.49.3-11]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.49.3 SR11: "A USE BEFORE REPORTING procedure
      *> shall not alter the value of any control data item." CTL, the
      *> control data item of R1, is the first item of GRP, and no
      *> statement of the procedure stores into it (kb/Work PB5890):
      *> MOVE, ADD and SUBTRACT CORRESPONDING store only the pairs OTH
      *> and OTA ("Data items within identifier-3 are selected to be
      *> moved to selected data items within identifier-4",
      *> §2023:14.9.25.4 GR11); SRC has no CTL. INITIALIZE GRP
      *> REPLACING NUMERIC DATA stores an item only if "the category of
      *> the elementary data item is one of the categories specified in
      *> the REPLACING phrase" (§2023:14.9.20.4 GR5c.2), and CTL is
      *> alphanumeric. A compiler that refuses lines 56 to 60 fails.
      *> Expected, per GENERATE: CNT + 1; MOVE CORR sets OTH 0005 and
      *> OTA QQQ; ADD CORR adds 5 to the numeric pair (0010); SUBTRACT
      *> CORR takes it back (0005); INITIALIZE BY 7 then BY 0 leaves
      *> OTH 0000; CTL keeps AA, then BB after the MOVE of M-1. The
      *> declarative "is invoked just before the named report group is
      *> produced" (§2023:14.9.49.4 GR8), once per GENERATE DE1, so
      *> CNT ends at 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5890K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5890K.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  GRP.
           05  CTL   PIC X(2) VALUE "AA".
           05  OTH   PIC 9(4) VALUE 0.
           05  OTA   PIC X(3) VALUE "ZZZ".
       01  SRC.
           05  OTH   PIC 9(4) VALUE 5.
           05  OTA   PIC X(3) VALUE "QQQ".
       01  CNT   PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROL IS CTL PAGE LIMIT 20.
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE CTL.
           03  COLUMN 4 PIC 9(4) SOURCE OTH OF GRP.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING DE1.
       U1-P.
           ADD 1 TO CNT.
           MOVE CORRESPONDING SRC TO GRP.
           ADD CORRESPONDING SRC TO GRP.
           SUBTRACT CORRESPONDING SRC FROM GRP.
           INITIALIZE GRP REPLACING NUMERIC DATA BY 7.
           INITIALIZE GRP REPLACING NUMERIC DATA BY 0.
           DISPLAY "USE " CTL " " OTH OF GRP " " OTA OF GRP.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE DE1.
           MOVE "BB" TO CTL.
           GENERATE DE1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "END " CNT " " CTL.
           GOBACK.
       END PROGRAM PB5890K.
      *>--- test
      *> id: pb362_declaratives_reference_boundary
      *> rules: [SR-14.9.49.3-4]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.49.3 SR4 (kb/Work PB362): "Procedure-names within a
      *> declarative section may be referenced in a different declarative
      *> section or in a nondeclarative procedure only with a PERFORM
      *> statement." The LEGAL half of the boundary, executed:
      *>   1. PERFORM DP1 THRU DP2 from the nondeclarative portion. DP1's
      *>      GO TO DP2 is a reference WITHIN its own section, which SR4
      *>      does not restrict. §2023:14.9.28.4 runs DP2's ADD, then control
      *>      returns at the end of DP2: N = 1.
      *>   2. PERFORM D1 (the section): DP1, GO TO DP2, ADD: N = 2.
      *>   3. PERFORM DP3, a paragraph of declarative section D2, whose
      *>      PERFORM DP2 references a DIFFERENT declarative section by
      *>      PERFORM, the one statement SR4 admits: N = 3.
      *> The refused half (a GO TO into a declarative section from outside
      *> it) is conformance:cases/14.9.49-USE/pb362-goto-into-declarative.
      *> EDITION: SR4 is COBOL-85's USE syntax rule, unchanged in 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB362DRB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb362drb-f1.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       DP1.
           GO TO DP2.
       DP2.
           ADD 1 TO N.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       DP3.
           PERFORM DP2.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           PERFORM DP1 THRU DP2.
           MOVE N TO N-E
           DISPLAY "AFTER-RANGE N=" N-E.
           PERFORM D1.
           MOVE N TO N-E
           DISPLAY "AFTER-SECTION N=" N-E.
           PERFORM DP3.
           MOVE N TO N-E
           DISPLAY "AFTER-CROSS N=" N-E.
           EXIT PROGRAM.
       END PROGRAM PB362DRB.
      *>--- test
      *> id: pb5090-use-file-twice-position
      *> rules: [SR-14.9.49.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5090 - 1985:VIII.4.8.3 SR3: "The same file-name must not appear in more than one USE AFTER EXCEPTION statement within
      *> the same Procedure Division." (cite.py: OK; 2023:14.9.49.3 SR8 says the same). RFILE1 is named by the USE statement of ERR-A and
      *> again by ERR-B's. The refusal stands at the file-name that REPEATS it, not at the ERR-B section header.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5090D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE1 ASSIGN TO "PB5090D.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE1.
       01  RREC PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-A SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE1.
       ERR-A-PARA.
           DISPLAY "ERROR A".
       ERR-B SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RFILE1.
       ERR-B-PARA.
           DISPLAY "ERROR B".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STOP RUN.
