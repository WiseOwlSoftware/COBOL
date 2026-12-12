      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_20_4-9
      *> rules: [1985-GR-XIII.3.20.4-9]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR9 (THE TYPE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTYPE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-COUNT PIC 9 VALUE 0.
       01  WS-COUNT-E PIC X.
       REPORT SECTION.
       RD  RPT.
       01  RH-GRP TYPE IS REPORT HEADING.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(5) VALUE "TITLE".
       01  DET-GRP TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RH-USE SECTION.
           USE BEFORE REPORTING RH-GRP.
       RH-PARA.
           ADD 1 TO WS-COUNT.
           DISPLAY "RH USE EXECUTED".
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET-GRP.
           GENERATE DET-GRP.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           MOVE WS-COUNT TO WS-COUNT-E
           DISPLAY "COUNT " WS-COUNT-E.
           EXIT PROGRAM.
       END PROGRAM RWTYPE.
      *>--- test
      *> id: pb5789-type-cf-final-twice-85
      *> rules: [1985-SR-XIII.3.20.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5789. §1985:XIII.3.20.3 SR2: "Report groups specified by REPORT
      *>   HEADING, PAGE HEADING, CONTROL HEADING FINAL, CONTROL FOOTING
      *>   FINAL, PAGE FOOTING, and REPORT FOOTING may each appear no
      *>   more than once". Two CONTROL FOOTING FINAL groups: refused
      *>   on CF2 with COBOL2749.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789F2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789F2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-OTH PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROLS ARE FINAL WS-KEY
           PAGE LIMIT 20 HEADING 1 FIRST DETAIL 5 LAST DETAIL 15
           FOOTING 18.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "D1".
       01 CF1 TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CF1".
       01 CF2 TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CF2".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5789-type-ch-final-twice-85
      *> rules: [1985-SR-XIII.3.20.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5789. §1985:XIII.3.20.3 SR2: "Report groups specified by REPORT
      *>   HEADING, PAGE HEADING, CONTROL HEADING FINAL, CONTROL FOOTING
      *>   FINAL, PAGE FOOTING, and REPORT FOOTING may each appear no
      *>   more than once". Two CONTROL HEADING FINAL groups: refused
      *>   on CH2 with COBOL2749.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789C2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789C2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-OTH PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROLS ARE FINAL WS-KEY
           PAGE LIMIT 20 HEADING 1 FIRST DETAIL 5 LAST DETAIL 15
           FOOTING 18.
       01 CH1 TYPE CH FINAL LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH1".
       01 CH2 TYPE CH FINAL LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH2".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5789-type-rh-twice-85
      *> rules: [1985-SR-XIII.3.20.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5789. §1985:XIII.3.20.3 SR2: "Report groups specified by REPORT
      *>   HEADING, PAGE HEADING, ... may each appear no more than
      *>   once". Two REPORT HEADING groups: refused on RH2 with
      *>   COBOL2749.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789R2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-OTH PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROLS ARE FINAL WS-KEY
           PAGE LIMIT 20 HEADING 1 FIRST DETAIL 5 LAST DETAIL 15
           FOOTING 18.
       01 RH1 TYPE RH LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RH1".
       01 RH2 TYPE RH LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RH2".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: g85_f30_06
      *> rules: [1985-SR-XIII.3.20.3-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.3 SR3 - PAGE HEADING and PAGE FOOTING report
      *> groups are permitted when the RD has a PAGE clause.
      * PAGE LIMIT 20 HEADING 1 FIRST DETAIL 3 LAST DETAIL 15
      * FOOTING 18.
      * PH: LINE 1; DE: LINE PLUS 1; PF: LINE 19.
      * DERIVATION: GENERATE 1 (GENERATE GR5b) processes PH: page
      * heading table 2 row 'A R', line 1 (3a), LINE-COUNTER 1 (4a).
      * DE: body
      * rule 3b, no body group on the page, presented on this page;
      * rule 4b third paragraph, LINE-COUNTER 1 < FIRST DETAIL 3, so
      * line 3; LINE-COUNTER 3.  GENERATE 2: trial 3+1 <= 15, line 4,
      * LINE-COUNTER 4.  TERMINATE: PF is the last group on each page
      * (TYPE GR7): page footing rule 3a line 19, rule 5c LINE-COUNTER
      * 19; no page advance, PAGE-COUNTER 1.
      * Printed lines in order: PH DE DE PF.
      * A leg fails if PH or PF is refused with a PAGE clause present,
      * or either group is not presented.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3006.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3006.RPT".
           SELECT CHK ASSIGN TO "G85F3006.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-PC   PIC 9     VALUE 0.
       01  WS-LC   PIC 999   VALUE 0.
       01  WS-PC-E PIC X.
       01  WS-LC-E PIC ZZ9.
       REPORT SECTION.
       RD  R1
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  PHG TYPE PAGE HEADING LINE NUMBER IS 1.
           05  COLUMN 1 PIC XX VALUE "PH".
       01  DTL TYPE DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC XX VALUE "DE".
       01  PFG TYPE PAGE FOOTING LINE NUMBER IS 19.
           05  COLUMN 1 PIC XX VALUE "PF".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DTL.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G1 PC " WS-PC-E " LC " WS-LC-E.
           GENERATE DTL.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "G2 PC " WS-PC-E " LC " WS-LC-E.
           TERMINATE R1.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "T  PC " WS-PC-E " LC " WS-LC-E.
           CLOSE PRT.
           PERFORM READ-BACK.
           EXIT PROGRAM.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:2) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3006.
      *>--- test
      *> id: pb5789-page-heading-without-page-85
      *> rules: [1985-SR-XIII.3.20.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5789. §1985:XIII.3.20.3 SR3: "Page heading and page
      *>   footing report groups may be specified only if a PAGE clause is
      *>   specified in the corresponding report description entry".
      *>   The RD has no PAGE clause: the page heading is refused with
      *>   COBOL0899.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789NP3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789NP3.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-OTH PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROLS ARE FINAL WS-KEY.
       01 PH1 TYPE PH LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "PH1".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5789-type-ch-twice-85
      *> rules: [1985-SR-XIII.3.20.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5789. §1985:XIII.3.20.3 SR4: "At most, one control heading report
      *>   group and one control footing report group can be specified
      *>   for each data-name or FINAL in the CONTROL clause". Two
      *>   CONTROL HEADING WS-KEY groups: refused on CH2 with
      *>   COBOL2749.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789K2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789K2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-OTH PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROLS ARE FINAL WS-KEY
           PAGE LIMIT 20 HEADING 1 FIRST DETAIL 5 LAST DETAIL 15
           FOOTING 18.
       01 CH1 TYPE CH WS-KEY LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH1".
       01 CH2 TYPE CH WS-KEY LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH2".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5789-type-operand-not-a-control-85
      *> rules: [1985-SR-XIII.3.20.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5789. §1985:XIII.3.20.3 SR4: "Data-name-1, data-name-2, and FINAL,
      *>   if present, must be specified in the CONTROL clause of the
      *>   corresponding report description entry". WS-OTH is not
      *>   a CONTROL operand: refused with COBOL0899.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789NC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789NC.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-OTH PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROLS ARE FINAL WS-KEY
           PAGE LIMIT 20 HEADING 1 FIRST DETAIL 5 LAST DETAIL 15
           FOOTING 18.
       01 CH1 TYPE CH WS-OTH LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH1".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "D1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_20_3-5
      *> rules: [1985-SR-XIII.3.20.3-5]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.20.3 SR5 (THE TYPE CLAUSE). A refusal: the rule
      *> forbids line 23 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6825 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X(3) VALUE "AAA".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 20 LINES
           HEADING 1
           FIRST DETAIL 3
           LAST DETAIL 18.
       01  TYPE IS PAGE HEADING.
           05  LINE 1.
               10  COLUMN 1 PIC X(3) SOURCE WS-KEY.
       01  DL TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_20_3-6
      *> rules: [1985-SR-XIII.3.20.3-6]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.20.3 SR6 (THE TYPE CLAUSE). A refusal: the rule
      *> forbids line 25 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6823 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWTYPE.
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
           CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES.
       01  TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1  PIC X(5) VALUE "DET-A".
       01  TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1  PIC X(5) VALUE "DET-B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
