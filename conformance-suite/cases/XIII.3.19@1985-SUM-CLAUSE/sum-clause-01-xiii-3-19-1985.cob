      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_3_19_2
      *> rules: [1985-FMT-XIII.3.19.2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.19.2 (THE SUM CLAUSE). A refusal: the rule forbids
      *> line 19 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL0001 there; a compiler that accepts it fails. Placed from
      *> the audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC 9(5) SUM UPON DTL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5910_reset_plain_qualified_control_85
      *> rules: [1985-FMT-XIII.3.19.2, 1985-SR-XIII.3.19.3-2, 1985-SR-XIII.3.19.3-4, 1985-SR-XIII.4.3.3-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5910 (review R1-1). The 1985 report-writer references that MAY be
      *>   qualified, each beside a RESET operand that may not and is written plain:
      *>   - SUM's UPON operand: §1985:XIII.3.19.3 SR2, "Data-name-1 may be qualified
      *>     by a report-name" (UPON D1 OF R1);
      *>   - GENERATE's operand: §1985:XIII.4.3.3 SR1, "Data-name-1 must name a type
      *>     detail report group and may be qualified by a report-name" (GENERATE D1
      *>     OF R1);
      *>   - the SUM addend and the SOURCE operand are identifiers, and §1985:III.2
      *>     says "an identifier consists of a data-name, together with its
      *>     qualifiers, subscripts, and reference-modifier, as required for
      *>     uniqueness of reference" (WS-AMT OF WS-REC; WS-AMT is declared twice);
      *>   - the CONTROL operand: §1985:XIII.3.7.3 SR1, "Data-name-1 may be
      *>     qualified" (WS-KEY OF WS-REC).
      *>   RESET ON WS-KEY is plain (§1985:XIII.3.19.3 SR4 permits no qualifier).
      *> DERIVATION. S1 is the sum counter; DISPLAY shows it with its operational sign
      *>   (§1985:XIII.3.19.4 GR1: "The sum counter is a compiler-generated numeric
      *>   data item with an operational sign"). §1985:XIII.3.19.4 GR9c: "If the SUM
      *>   clause contains the UPON phrase, the addends are subtotalled when a
      *>   GENERATE statement for the designated detail report group is executed".
      *>   GR12: "If an explicit RESET phrase is specified, then the report writer
      *>   control system will set the sum counter to zero at the time that the
      *>   report writer control system is processing the designated level of the
      *>   control hierarchy". CF-USE displays the prior control values
      *>   (§1985:XIII.3.20.4 GR13a).
      *>   GENERATE 1 (KEY 1, SUB 1): no break; S1 = 3.
      *>   GENERATE 2 (SUB 2): a minor break, CF1 presented: CF 1 1 +03; the WS-SUB
      *>     level is not the RESET level, so S1 stays 3; then S1 = 6.
      *>   GENERATE 3 (KEY 2): a major break; CF1 (the minor level is processed with
      *>     it, §1985:XIII.3.20.4 GR6): CF 1 2 +06; the WS-KEY level resets S1 to 0;
      *>     then S1 = 3.
      *>   TERMINATE: every control footing: CF 2 2 +03.
      *> Fails if a permitted qualifier is refused at 85, or the RESET level is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5910RP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5910RP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          02 WS-KEY PIC 9 VALUE 1.
          02 WS-SUB PIC 9 VALUE 1.
          02 WS-AMT PIC 9 VALUE 3.
       01 WS-OTHER.
          02 WS-AMT PIC 9 VALUE 7.
       01  WS-KEY-E PIC X.
       01  WS-SUB-E PIC X.
       01  S1-E PIC +99.
       REPORT SECTION.
       RD R1 CONTROLS ARE WS-KEY OF WS-REC WS-SUB.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-AMT OF WS-REC.
       01 CF1 TYPE CF WS-SUB LINE PLUS 1.
          02 S1 COLUMN 1 PIC 99 SUM WS-AMT OF WS-REC UPON D1 OF R1
                RESET ON WS-KEY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF1.
       CF-USE-P.
           MOVE WS-KEY TO WS-KEY-E
           MOVE WS-SUB TO WS-SUB-E
           MOVE S1 TO S1-E
           DISPLAY "CF " WS-KEY-E " " WS-SUB-E " " S1-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1 OF R1.
           MOVE 2 TO WS-SUB.
           GENERATE D1 OF R1.
           MOVE 2 TO WS-KEY.
           GENERATE D1 OF R1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5910RP.
      *>--- test
      *> id: pb5910-sum-reset-qualified-85
      *> rules: [1985-FMT-XIII.3.19.2, 1985-SR-XIII.3.19.3-4]
      *> portable: unverified
      *>---
      *> kb/Work PB5910 (review R1-1). The RESET phrase's operand is data-name-2 of the
      *>   SUM clause's general format, and §1985:III.2 says a 'data-name' "must not
      *>   be reference-modified, subscripted, or qualified unless specifically
      *>   permitted by the rules of the format". §1985:XIII.3.19.3 SR4 permits
      *>   nothing: "Data-name-2 must be one of the data-names specified in the
      *>   CONTROL clause for this report". ISO/IEC 1989:2002 13.16.52.2 SR7 first
      *>   permits it: "Data-name-3 may be qualified and reference modified". The
      *>   CONTROL operands are plain; RESET ON names WS-KEY OF WS-GRP. Expected:
      *>   COBOL0900 at 85 at the RESET operand. Fails if the RESET operand's
      *>   qualifier is not asked at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5910RQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5910RQ.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          02 WS-KEY PIC 9 VALUE 1.
          02 WS-SUB PIC 9 VALUE 1.
          02 WS-AMT PIC 9 VALUE 3.
       REPORT SECTION.
       RD R1 CONTROLS ARE WS-KEY WS-SUB.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-KEY.
       01 CF1 TYPE CF WS-SUB LINE PLUS 1.
          02 COLUMN 1 PIC 99 SUM WS-AMT RESET ON WS-KEY OF WS-GRP.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-XIII_3_19_4-1
      *> rules: [1985-GR-XIII.3.19.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.19.4 GR1 (THE SUM CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "RPTOUT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9V99.
       01  WS-OUT PIC 999.99.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9.99 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT-N COLUMN 1 PIC 9(3)V9 SUM WS-AMT.
           05  TOT-E COLUMN 10 PIC ZZ9.9 SUM WS-AMT.
           05  TOT-X COLUMN 20 PIC X(4) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 9.57 TO WS-AMT.
           GENERATE DET.
           GENERATE DET.
           MOVE TOT-N TO WS-OUT.
           DISPLAY "NUMERIC " WS-OUT.
           MOVE TOT-E TO WS-OUT.
           DISPLAY "EDITED  " WS-OUT.
           MOVE TOT-X TO WS-OUT.
           DISPLAY "ALPHANUM " WS-OUT.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM SUMCTR.
      *>--- test
      *> id: pb5247_alphanumeric_sum_counter_18_digits
      *> rules: [1985-GR-XIII.3.19.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5247. §1985:XIII.3.19.4 GR1 c.: "If the associated
      *> data item is alphanumeric or alphanumeric edited, the size of
      *> the sum counter is the size of that data item, excluding any
      *> editing characters, or 18 characters, whichever is smaller,
      *> and the sum counter is an integer." GR4 then moves the counter
      *> into the item by the MOVE rules. So the X(20) entry below has
      *> an 18-digit integer counter holding 2 (1.005 + 1.005, its
      *> fraction dropped), and the alphanumeric MOVE left-justifies
      *> its 18 digits and space-fills the last two positions; a MOVE
      *> of the counter to an X(20) item shows the same image. The 2002
      *> text sizes the counter from all 20 positions, so a compiler
      *> applying it at 85 shows twenty digits and fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5247S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5247R.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A PIC S9(3)V999 VALUE 1.005.
       01  WS-X PIC X(20).
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC -9(3).999 SOURCE WS-A.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  C4 COLUMN 30 PIC X(20) SUM WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DL.
           GENERATE DL.
           MOVE C4 TO WS-X.
           DISPLAY "[" WS-X "]".
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM PB5247S.
      *>--- test
      *> id: pb5789_generate_report_name_no_detail_85
      *> rules: [1985-GR-XIII.3.19.4-11, 1985-GR-XIII.3.19.4-9]
      *> accept: [85]
      *>---
      *> kb/Work PB5789. GENERATE report-name on a report with no
      *>   detail report group: §1985:XIII.3.20.4 GR11 performs step 11a
      *>   "as though the description of the report included exactly
      *>   one detail report group".
      *> DERIVATION. §1985:XIII.3.19.4 GR11: "The subtotalling that
      *>   occurs when a GENERATE report-name statement is executed is
      *>   discussed in the appropriate paragraph"; §1985:XIII.3.20.4
      *>   GR11 a: "The report writer control system performs any
      *>   subtotalling that has been designated for the detail report
      *>   group". SK SUM WS-A has no UPON, so it subtotals on every
      *>   GENERATE (§1985:XIII.3.19.4 GR9c): 1 + 2 = 3 before the
      *>   break on WS-KEY, "CF-K +003"; then 4, "CF-K +004" at
      *>   TERMINATE. SF SUM SK rolls each forward (GR9b): "CF-F +007".
      *>   A sum counter DISPLAYs with its operational sign (GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789ND.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789ND.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-A   PIC 99 VALUE 0.
       01  SK-E PIC +999.
       01  SF-E PIC +999.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL WS-KEY.
       01 CFK TYPE CF WS-KEY LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-KEY.
          02 SK COLUMN 3 PIC 999 SUM WS-A.
       01 CFF TYPE CF FINAL LINE PLUS 1.
          02 SF COLUMN 3 PIC 999 SUM SK.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CK-USE SECTION.
           USE BEFORE REPORTING CFK.
       CK-USE-P.
           MOVE SK TO SK-E
           DISPLAY "CF-K " SK-E.
       CF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CF-USE-P.
           MOVE SF TO SF-E
           DISPLAY "CF-F " SF-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           MOVE 1 TO WS-A.
           GENERATE R1.
           MOVE 2 TO WS-A.
           GENERATE R1.
           MOVE 2 TO WS-KEY.
           MOVE 4 TO WS-A.
           GENERATE R1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5789ND.
      *>--- test
      *> id: pb5789_generate_report_name_one_detail_85
      *> rules: [1985-GR-XIII.3.19.4-11, 1985-GR-XIII.3.19.4-9]
      *> accept: [85]
      *>---
      *> kb/Work PB5789. GENERATE report-name on a report with one
      *>   detail report group: subtotalled, the detail not presented
      *>   (§1985:XIII.3.20.4 GR11d.
      *> DERIVATION. §1985:XIII.3.19.4 GR11: "The subtotalling that
      *>   occurs when a GENERATE report-name statement is executed is
      *>   discussed in the appropriate paragraph"; §1985:XIII.3.20.4
      *>   GR11 a: "The report writer control system performs any
      *>   subtotalling that has been designated for the detail report
      *>   group". SK SUM WS-A has no UPON, so it subtotals on every
      *>   GENERATE (§1985:XIII.3.19.4 GR9c): 1 + 2 = 3 before the
      *>   break on WS-KEY, "CF-K +003"; then 4, "CF-K +004" at
      *>   TERMINATE. SF SUM SK rolls each forward (GR9b): "CF-F +007".
      *>   A sum counter DISPLAYs with its operational sign (GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5789OD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5789OD.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-KEY PIC 9 VALUE 1.
       01 WS-A   PIC 99 VALUE 0.
       01  SK-E PIC +999.
       01  SF-E PIC +999.
       REPORT SECTION.
       RD R1 CONTROL IS FINAL WS-KEY.
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC XX VALUE "DE".
       01 CFK TYPE CF WS-KEY LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-KEY.
          02 SK COLUMN 3 PIC 999 SUM WS-A.
       01 CFF TYPE CF FINAL LINE PLUS 1.
          02 SF COLUMN 3 PIC 999 SUM SK.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CK-USE SECTION.
           USE BEFORE REPORTING CFK.
       CK-USE-P.
           MOVE SK TO SK-E
           DISPLAY "CF-K " SK-E.
       CF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CF-USE-P.
           MOVE SF TO SF-E
           DISPLAY "CF-F " SF-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           MOVE 1 TO WS-A.
           GENERATE R1.
           MOVE 2 TO WS-A.
           GENERATE R1.
           MOVE 2 TO WS-KEY.
           MOVE 4 TO WS-A.
           GENERATE R1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5789OD.
