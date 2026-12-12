      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_4_9_2
      *> rules: [1985-FMT-XIII.4.9.2]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.9.2 (THE USE BEFORE REPORTING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UBR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES HEADING 1 FIRST DETAIL 3.
       01  RPT-HEAD TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  RPT-DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       BEFORE-HEAD SECTION.
           USE BEFORE REPORTING RPT-HEAD.
       BEFORE-HEAD-PARA.
           DISPLAY "BEFORE HEAD".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT-DET.
           DISPLAY "AFTER GENERATE".
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM UBR.
      *>--- test
      *> id: g85_f06_08
      *> rules: [1985-GR-XIII.4.9.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.9.4 GR1 - USE BEFORE REPORTING declaratives in
      *>   a containing program (G85F0608) AND in the program it
      *>   contains (G85F0608I), each for its own report; each
      *>   declarative is invoked just before its detail group is
      *>   produced (§1985:XIII.3.20.4 GR11: subtotalling, then the USE
      *>   procedure, then formatting and presentation).
      *> The proof of "just before": the declarative reads the
      *>   report's LINE-COUNTER before the group is presented, the
      *>   main line reads it after. PAGE LIMIT 20 LINES, FIRST DETAIL
      *>   3, LAST DETAIL 15; DET is LINE PLUS 1 with no NEXT GROUP
      *>   (§1985:XIII.3.10.8 Table 3 row "R": GR3b, GR4b, GR6d):
      *>   INITIATE sets LINE-COUNTER to 0 (§1985:XIII.3.5.6 GR4); the
      *>   first DET goes on FIRST DETAIL line 3 (4b, 0 < 3), the
      *>   second on 3 + 1 = 4; after each the setting is that line
      *>   (6d). A declarative run after presentation would read 03 and
      *>   04, one never run prints no USE line, and one in the
      *>   contained program ignored prints no "I USE" line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0608.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT O-RPT-FILE ASSIGN TO G85F08O.
       DATA DIVISION.
       FILE SECTION.
       FD  O-RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS O-RPT.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 9(2).
       01  WS-V  PIC X(4) VALUE "MAIN".
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  O-RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15.
       01  O-DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) SOURCE WS-V.
       PROCEDURE DIVISION.
       DECLARATIVES.
       O-USE SECTION.
           USE BEFORE REPORTING O-DET.
       O-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "O USE LC=" WS-LC-E.
           MOVE "DECL" TO WS-V.
       END DECLARATIVES.
       O-MAIN SECTION.
       O-MAIN-P.
           OPEN OUTPUT O-RPT-FILE.
           INITIATE O-RPT.
           GENERATE O-DET.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "O AFTER LC=" WS-LC-E.
           GENERATE O-DET.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "O AFTER LC=" WS-LC-E.
           TERMINATE O-RPT.
           CLOSE O-RPT-FILE.
           CALL "G85F0608I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0608I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I-RPT-FILE ASSIGN TO G85F08I.
       DATA DIVISION.
       FILE SECTION.
       FD  I-RPT-FILE
           LABEL RECORDS ARE STANDARD
           REPORT IS I-RPT.
       WORKING-STORAGE SECTION.
       01  WS-ILC PIC 9(2).
       01  WS-IV  PIC X(4) VALUE "INNR".
       01  WS-ILC-E PIC Z9.
       REPORT SECTION.
       RD  I-RPT
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 15.
       01  I-DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) SOURCE WS-IV.
       PROCEDURE DIVISION.
       DECLARATIVES.
       I-USE SECTION.
           USE BEFORE REPORTING I-DET.
       I-USE-P.
           MOVE LINE-COUNTER TO WS-ILC.
           MOVE WS-ILC TO WS-ILC-E
           DISPLAY "I USE LC=" WS-ILC-E.
       END DECLARATIVES.
       I-MAIN SECTION.
       I-MAIN-P.
           OPEN OUTPUT I-RPT-FILE.
           INITIATE I-RPT.
           GENERATE I-DET.
           MOVE LINE-COUNTER TO WS-ILC.
           MOVE WS-ILC TO WS-ILC-E
           DISPLAY "I AFTER LC=" WS-ILC-E.
           TERMINATE I-RPT.
           CLOSE I-RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F0608I.
       END PROGRAM G85F0608.
      *>--- test
      *> id: 1985-GR-XIII_4_9_4-2
      *> rules: [1985-GR-XIII.4.9.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.9.4 GR2 (THE USE BEFORE REPORTING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-CNT PIC 9 VALUE 0.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES FIRST DETAIL 3.
       01  RPT-HEAD TYPE IS REPORT HEADING.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       01  DETL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC 9 SOURCE WS-CNT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-SECT SECTION.
           USE BEFORE REPORTING RPT-HEAD.
       RH-PARA.
           PERFORM RH-SHOW.
           GO TO RH-EXIT.
       RH-SHOW.
           DISPLAY "BEFORE HEADING".
       RH-EXIT.
           EXIT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           DISPLAY "INITIATED".
           GENERATE DETL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RWUSE.
      *>--- test
      *> id: 1985-GR-XIII_4_9_4-5
      *> rules: [1985-GR-XIII.4.9.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.9.4 GR5 (THE USE BEFORE REPORTING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEBR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES FIRST DETAIL 3.
       01  RPT-HD TYPE IS REPORT HEADING.
           02  LINE NUMBER IS 1.
               03  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(3) VALUE "ROW".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-USE SECTION.
           USE BEFORE REPORTING RPT-HD.
       RH-PARA.
           DISPLAY "BEFORE RH".
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM USEBR.
      *>--- test
      *> id: pb5775-use-before-reporting-homonym-85
      *> rules: [1985-SR-XIII.4.9.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5775. §1985:IV.4.3.8.1 SRL2.1 (cite.py: OK): "For each nonunique
      *> user-defined name that is explicitly referenced, uniqueness must be
      *> established through a sequence of qualifiers which precludes any
      *> ambiguity of reference." Working-Storage DA and report group DA are two
      *> declarations of one user-defined name, and USE BEFORE REPORTING DA
      *> names it unqualified: the program is refused, and DA OF R1 is the
      *> spelling of the report entry. A compiler that resolves the report
      *> group name in a namespace of its own compiles it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "m4u.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01 DA PIC X VALUE "W".
       REPORT SECTION.
       RD R-1.
       01 DA TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DA.
       D1P.
           DISPLAY "BEFORE".
       END DECLARATIVES.
       M SECTION.
       P1.
           OPEN OUTPUT RPT.
           INITIATE R-1.
           GENERATE DA OF R-1.
           TERMINATE R-1.
           CLOSE RPT.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_4_9_3-3
      *> rules: [1985-SR-XIII.4.9.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.4.9.3 SR3 (THE USE BEFORE REPORTING STATEMENT). A
      *> refusal: the rule forbids line 25 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL2378 there; a compiler that
      *> accepts it fails. Placed from written and run by the triage of
      *> the drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWUSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES FIRST DETAIL 3.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-PARA.
           GENERATE DL.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5254-perform-range-generate-85
      *> rules: [1985-SR-XIII.4.9.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5254 - §1985:XIII.4.9.3 SR3, second sentence: "A PERFORM statement in a USE BEFORE REPORTING procedure must
      *> not have GENERATE, INITIATE, or TERMINATE statements in its range." (cite.py: OK). The PERFORM names a paragraph of another declarative section whose one statement is a GENERATE: the range holds it.
      *> COBOL-2002 and later keep only the first sentence and make the executed case the run-time EC-FLOW-REPORT (§2023:14.9.49.4
      *> GR10), so the program compiles there (conformance:pb326_flow_report_unconditional). Refused at 85 with COBOL7234 at the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPERF1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES FIRST DETAIL 3.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-PARA.
           PERFORM GEN-PARA.
       ERR-USE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-FILE.
       GEN-PARA.
           GENERATE DL.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5254-perform-range-transitive-terminate-85
      *> rules: [1985-SR-XIII.4.9.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5254 - §1985:XIII.4.9.3 SR3, second sentence: "A PERFORM statement in a USE BEFORE REPORTING procedure must
      *> not have GENERATE, INITIATE, or TERMINATE statements in its range." (cite.py: OK). The PERFORM names the range MID-PARA THRU MID-END; MID-PARA PERFORMs FIN-PARA, whose TERMINATE is executed as the result of a transfer of control in the range (§1985:VI.6.21.4 GR11, the range of a PERFORM).
      *> COBOL-2002 and later keep only the first sentence and make the executed case the run-time EC-FLOW-REPORT (§2023:14.9.49.4
      *> GR10), so the program compiles there (conformance:pb326_flow_report_unconditional). Refused at 85 with COBOL7234 at the PERFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWPERF2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES FIRST DETAIL 3.
       01  PHG TYPE IS PAGE HEADING.
           05  LINE NUMBER IS 1.
               10  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DL TYPE IS DETAIL.
           05  LINE NUMBER IS PLUS 1.
               10  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-PARA.
           PERFORM MID-PARA THRU MID-END.
       ERR-USE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RPT-FILE.
       MID-PARA.
           PERFORM FIN-PARA.
       MID-END.
           EXIT.
       FIN-PARA.
           TERMINATE RPT.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5885-random-read-relative-key-control-85
      *> rules: [1985-SR-XIII.4.9.3-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.9.3 SR4: "A USE BEFORE REPORTING procedure must
      *> not alter the value of any control data item." RK, a control
      *> data item, is the RELATIVE KEY item of RELR (ACCESS RANDOM).
      *> §1985:VIII.4.5.4 GR14 moves the relative record number into
      *> it only on "the execution of a format 1 READ statement"; the
      *> procedure's random (format 2) READ takes RK as its input and
      *> stores nothing into it, so the program is legal (kb/Work
      *> PB5885 review R1-1). A compiler that refuses it fails. The
      *> report has no detail line generated, so the procedure never
      *> runs and RELR is never opened; the run prints OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5885RR85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5885RR85.RPT".
           SELECT RELR ASSIGN TO "PB5885RR85.REL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM RELATIVE KEY IS RK.
       DATA DIVISION.
       FILE SECTION.
       FD  RELR.
       01  RELR-REC PIC X(5).
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  RK    PIC 9(4) VALUE 1.
       01  WN    PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROL IS RK PAGE LIMIT 20.
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC 9(4) SOURCE RK.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING DE1.
       U1-P.
           READ RELR INVALID KEY MOVE 1 TO WN.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           OPEN OUTPUT RPT.
           INITIATE R1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "OK".
           EXIT PROGRAM.
       END PROGRAM PB5885RR85.
      *>--- test
      *> id: pb5885-read-control-record-area-85
      *> rules: [1985-SR-XIII.4.9.3-4]
      *> portable: unverified
      *>---
      *> §1985:XIII.4.9.3 SR4: "A USE BEFORE REPORTING procedure must
      *> not alter the value of any control data item." IN-KEY, the
      *> control data item of R1, is in the record of INF, and the
      *> procedure's READ INF makes the next record available in that
      *> record area, so it alters IN-KEY as a MOVE to IN-KEY would
      *> (kb/Work PB5885). A compiler that accepts line 39 fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5885RA85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5885RA85.RPT".
           SELECT INF ASSIGN TO "PB5885RA85.IN".
       DATA DIVISION.
       FILE SECTION.
       FD  INF.
       01  IN-REC.
           05  IN-KEY PIC X(2).
           05  IN-AMT PIC 9(3).
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WEOF  PIC 9 VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROL IS IN-KEY PAGE LIMIT 20.
       01  DE1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) SOURCE IN-KEY.
           03  COLUMN 4 PIC 9(3) SOURCE IN-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U1 SECTION.
           USE BEFORE REPORTING DE1.
       U1-P.
           READ INF AT END MOVE 1 TO WEOF.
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
      *> id: pb5890_corresponding_initialize_keep_control_85
      *> rules: [1985-SR-XIII.4.9.3-4]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.9.3 SR4: "A USE BEFORE REPORTING procedure must
      *> not alter the value of any control data item." CTL, the
      *> control data item of R1, is the first item of GRP, and no
      *> statement of the procedure stores into it (kb/Work PB5890):
      *> MOVE, ADD and SUBTRACT CORRESPONDING store only the pairs
      *> OTH and OTA (§1985:VI.6.19.4 GR1: "selected items within
      *> identifier-1 are moved to selected items within
      *> identifier-2"); SRC has no CTL. INITIALIZE GRP REPLACING
      *> NUMERIC DATA initializes an item "only if it belongs to the
      *> category specified" (§1985:VI.6.17.4 GR2), and CTL is
      *> alphanumeric. A compiler that refuses lines 55 to 59 fails.
      *> Expected, per GENERATE: CNT + 1; MOVE CORR sets OTH 0005 and
      *> OTA QQQ; ADD CORR adds 5 to the numeric pair (0010); SUBTRACT
      *> CORR takes it back (0005); INITIALIZE BY 7 then BY 0 leaves
      *> OTH 0000; CTL keeps AA, then BB after the MOVE of M-1. The
      *> procedure "is invoked just before the named report group is
      *> produced" (§1985:XIII.4.9.4 GR1), once per GENERATE DE1, so
      *> CNT ends at 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5890K85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "PB5890K85.RPT".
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
       01  OTH-E1 PIC ZZZ9.
       01  CNT-E PIC X.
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
           MOVE OTH OF GRP TO OTH-E1
           DISPLAY "USE " CTL " " OTH-E1 " " OTA OF GRP.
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
           MOVE CNT TO CNT-E
           DISPLAY "END " CNT-E " " CTL.
           EXIT PROGRAM.
       END PROGRAM PB5890K85.
