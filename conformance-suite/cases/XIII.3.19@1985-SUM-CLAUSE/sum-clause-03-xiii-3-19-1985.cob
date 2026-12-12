      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_19_4-7
      *> rules: [1985-GR-XIII.3.19.4-7]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.19.4 GR7 (THE SUM CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMGR7.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY            PIC X.
       01  WS-AMT            PIC 9.
       01  WS-SUM            PIC 9(3).
       01  WS-SUM-E PIC ZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-KEY
           PAGE LIMIT IS 60 LINES.
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1  PIC X  SOURCE WS-KEY.
           05  COLUMN 5  PIC 9  SOURCE WS-AMT.
       01  CF-GRP TYPE IS CONTROL FOOTING WS-KEY
           LINE NUMBER IS PLUS 1.
           05  SUM-AMT COLUMN 10 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-SEC SECTION.
           USE BEFORE REPORTING CF-GRP.
       CF-PARA.
           MOVE SUM-AMT TO WS-SUM.
           MOVE WS-SUM TO WS-SUM-E
           DISPLAY "CF " WS-SUM-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE "A" TO WS-KEY.
           MOVE 1 TO WS-AMT.
           GENERATE DET-LINE.
           MOVE 2 TO WS-AMT.
           GENERATE DET-LINE.
           MOVE "B" TO WS-KEY.
           MOVE 4 TO WS-AMT.
           GENERATE DET-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM SUMGR7.
      *>--- test
      *> id: 1985-GR-XIII_3_19_4-9
      *> rules: [1985-GR-XIII.3.19.4-9]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.19.4 GR9 (THE SUM CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CROSSFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "crossft.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY  PIC 9  VALUE 1.
       01  WS-AMT1 PIC 99 VALUE 0.
       01  WS-AMT2 PIC 99 VALUE 0.
       01  WS-D1   PIC 999.
       01  WS-D2   PIC 999.
       01  WS-D3   PIC 9999.
       01  WS-D4   PIC 9999.
       01  WS-D4-E PIC ZZZ9.
       01  WS-D1-E PIC ZZ9.
       01  WS-D2-E PIC ZZ9.
       01  WS-D3-E PIC ZZZ9.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-KEY.
       01  DE-1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC 99 SOURCE IS WS-AMT1.
           02  COLUMN NUMBER IS 4 PIC 99 SOURCE IS WS-AMT2.
       01  CF-K TYPE IS CONTROL FOOTING WS-KEY LINE NUMBER IS PLUS 1.
           02  SUB-A COLUMN NUMBER IS 1 PIC 999 SUM WS-AMT1.
           02  SUB-B COLUMN NUMBER IS 5 PIC 999 SUM WS-AMT2.
           02  CROSS COLUMN NUMBER IS 9 PIC 9999 SUM SUB-A SUB-B.
       01  CF-F TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           02  GRAND COLUMN NUMBER IS 1 PIC 9999 SUM CROSS.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING CF-F.
       D1-P.
           MOVE GRAND TO WS-D4.
           MOVE WS-D4 TO WS-D4-E
           DISPLAY "FINAL FOOTING GRAND=" WS-D4-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R1.
           MOVE 1 TO WS-KEY MOVE 1 TO WS-AMT1 MOVE 10 TO WS-AMT2.
           PERFORM GEN-P.
           MOVE 1 TO WS-KEY MOVE 2 TO WS-AMT1 MOVE 20 TO WS-AMT2.
           PERFORM GEN-P.
           MOVE 2 TO WS-KEY MOVE 4 TO WS-AMT1 MOVE 40 TO WS-AMT2.
           PERFORM GEN-P.
           TERMINATE R1.
           CLOSE RPT.
           EXIT PROGRAM.
       GEN-P.
           GENERATE DE-1.
           MOVE SUB-A TO WS-D1.
           MOVE SUB-B TO WS-D2.
           MOVE CROSS TO WS-D3.
           MOVE GRAND TO WS-D4.
           MOVE WS-D1 TO WS-D1-E
           MOVE WS-D2 TO WS-D2-E
           MOVE WS-D3 TO WS-D3-E
           MOVE WS-D4 TO WS-D4-E
           DISPLAY "GENERATE A=" WS-D1-E " B=" WS-D2-E " CROSS=" WS-D3-E
               " GRAND=" WS-D4-E.
       END PROGRAM CROSSFT.
      *>--- test
      *> id: pb5894_crossfoot_in_definition_order_85
      *> rules: [1985-GR-XIII.3.19.4-9]
      *> accept: [85]
      *>---
      *> kb/Work PB5894. 1985:XIII.3.19.4 GR9a: "Crossfooting is
      *> performed according to the sequence in which sum counters are
      *> defined within the control footing report group. That is, all
      *> crossfooting into the first sum counter defined in the control
      *> footing report group is completed, and then all crossfooting
      *> into the second sum counter defined in the control footing
      *> report group is completed." XIII.3.20.4 GR10 a) crossfoots,
      *> b) rolls forward, c) runs the USE procedure.
      *> DERIVATION. Each footing subtotals WS-A (1 + 2 = 3, then 4)
      *> into SC and T1 (GR9c). Crossfooting then runs in definition
      *> order, each addend read as it stands at that moment:
      *> SA = SB (still 0) + SC = 3; SB = SC = 3; T3 = T2 (still 0)
      *> = 0; T2 = T1 = 3; T4 = T1 = 3; W, several addends defined
      *> earlier in mixed order, = T1 + SB + SC + T3 = 3+3+3+0 = 9.
      *> The second footing: 4 4 4 0 4 4 4 12. Rolling forward into
      *> the FINAL footing reads each counter after its crossfoot:
      *> GA = 3 + 4 = 7, GT = 0 + 0 = 0. A sum counter has an
      *> operational sign (GR1), so DISPLAY shows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5894A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5894A.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9  VALUE 1.
       01  WS-A   PIC 99 VALUE 0.
       01  SA-E PIC +999.
       01  SB-E PIC +999.
       01  SC-E PIC +999.
       01  T3-E PIC +999.
       01  T1-E PIC +999.
       01  T2-E PIC +999.
       01  T4-E PIC +999.
       01  W-E PIC +999.
       01  GA-E PIC +999.
       01  GT-E PIC +999.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-KEY.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  CFK TYPE CF WS-KEY LINE PLUS 1.
           02  SA COLUMN 1  PIC 999 SUM SB SC.
           02  SB COLUMN 5  PIC 999 SUM SC.
           02  SC COLUMN 9  PIC 999 SUM WS-A.
           02  T3 COLUMN 13 PIC 999 SUM T2.
           02  T1 COLUMN 17 PIC 999 SUM WS-A.
           02  T2 COLUMN 21 PIC 999 SUM T1.
           02  T4 COLUMN 25 PIC 999 SUM T1.
           02  W  COLUMN 29 PIC 999 SUM T1 SB SC T3.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           02  GA COLUMN 1  PIC 999 SUM SA.
           02  GT COLUMN 5  PIC 999 SUM T3.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFK-USE SECTION.
           USE BEFORE REPORTING CFK.
       CFK-USE-P.
           MOVE SA TO SA-E
           MOVE SB TO SB-E
           MOVE SC TO SC-E
           MOVE T3 TO T3-E
           MOVE T1 TO T1-E
           MOVE T2 TO T2-E
           MOVE T4 TO T4-E
           MOVE W TO W-E
           DISPLAY "CF " SA-E " " SB-E " " SC-E " " T3-E " " T1-E " "
               T2-E " "
               T4-E " " W-E.
       CFF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CFF-USE-P.
           MOVE GA TO GA-E
           MOVE GT TO GT-E
           DISPLAY "FINAL " GA-E " " GT-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           MOVE 1 TO WS-A. GENERATE D1.
           MOVE 2 TO WS-A. GENERATE D1.
           MOVE 2 TO WS-KEY.
           MOVE 4 TO WS-A. GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5894A.
      *>--- test
      *> id: pb5895_sum_counter_its_own_addend_85
      *> rules: [1985-GR-XIII.3.19.4-9]
      *> accept: [85]
      *>---
      *> kb/Work PB5895. 1985:XIII.3.19.4 GR9a: "When one of the
      *> addends is the sum counter defined by the data description
      *> entry in which that SUM clause appears, the initial value of
      *> that sum counter at the time of summation is used in the
      *> summing operation", and crossfooting runs in the order the
      *> counters are defined. XIII.3.19.3 SR1 admits a sum counter of
      *> the same report group as an addend, and no 1985 rule forbids
      *> a self addend or two counters that sum each other (the 2002
      *> and later SR4e refusal is not in this edition).
      *> DERIVATION. Footing 1 subtotals WS-A (1 + 2 = 3) into S5, Y
      *> and Q (GR9c). Crossfooting, in definition order:
      *> S5 = 3 + its own 3 = 6; X (0 so far, RESET ON FINAL) = 0 +
      *> Y 3 + its own 0 = 3; Z = 0 + (Z 0 + Y 3 + Z 0) = 3, Z added
      *> twice as written (GR10); P = Q 3 = 3; Q = 3 + P 3 = 6.
      *> Rolling forward: G5 = 6, GX = 3. Only S5, Y, P and Q reset
      *> (GR12). Footing 2 subtotals 4: S5 = 4 + 4 = 8;
      *> X = 3 + 4 + its own 3 = 10; Z = 3 + (3 + 4 + 3) = 13; P = 4;
      *> Q = 4 + 4 = 8. G5 = 6 + 8 = 14, GX = 3 + 10 = 13.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5895A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5895A.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC 9  VALUE 1.
       01  WS-A   PIC 99 VALUE 0.
       01  S5-E PIC +999.
       01  Y-E PIC +999.
       01  X-E PIC +999.
       01  Z-E PIC +999.
       01  P-E PIC +999.
       01  Q-E PIC +999.
       01  G5-E PIC +999.
       01  GX-E PIC +999.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-KEY.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  CFK TYPE CF WS-KEY LINE PLUS 1.
           02  S5 COLUMN 1  PIC 999 SUM WS-A S5.
           02  Y  COLUMN 5  PIC 999 SUM WS-A.
           02  X  COLUMN 9  PIC 999 SUM Y X RESET ON FINAL.
           02  Z  COLUMN 13 PIC 999 SUM Z Y Z RESET ON FINAL.
           02  P  COLUMN 17 PIC 999 SUM Q.
           02  Q  COLUMN 21 PIC 999 SUM WS-A P.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           02  G5 COLUMN 1  PIC 999 SUM S5.
           02  GX COLUMN 5  PIC 999 SUM X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFK-USE SECTION.
           USE BEFORE REPORTING CFK.
       CFK-USE-P.
           MOVE S5 TO S5-E
           MOVE Y TO Y-E
           MOVE X TO X-E
           MOVE Z TO Z-E
           MOVE P TO P-E
           MOVE Q TO Q-E
           DISPLAY "CF " S5-E " " Y-E " " X-E " " Z-E " " P-E " " Q-E.
       CFF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CFF-USE-P.
           MOVE G5 TO G5-E
           MOVE GX TO GX-E
           DISPLAY "FINAL " G5-E " " GX-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           MOVE 1 TO WS-A. GENERATE D1.
           MOVE 2 TO WS-A. GENERATE D1.
           MOVE 2 TO WS-KEY.
           MOVE 4 TO WS-A. GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           EXIT PROGRAM.
       END PROGRAM PB5895A.
      *>--- test
      *> id: 1985-SR-XIII_3_19_3-1
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.19.3 SR1 (THE SUM CLAUSE). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2750 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMTST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       77  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC A(5) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5253_sum_counter_of_another_report_refused_at_85
      *> rules: [1985-SR-XIII.3.19.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5253. §1985:XIII.3.19.3 SR1: with no UPON phrase a
      *> sum counter named as an addend "must be defined either in the
      *> same report group that contains this SUM clause or in a report
      *> group which is at a lower level in the control hierarchy of
      *> this report". ATOT is a counter of RPT, named by RPT2's SUM
      *> clause, so it is in neither, and the program is refused at 85
      *> (COBOL2731, line 39). COBOL-2002 removed the restriction for a
      *> different report description (§2002:13.16.52.2 SR3g); its
      *> acceptance is cases/13.18.54-SUM/pb5253_sum_counter_of_another_report.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5253B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFIL ASSIGN TO PB5253BR.
       DATA DIVISION.
       FILE SECTION.
       FD  RFIL REPORTS ARE RPT RPT2.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC S9(3)V9 VALUE -5.5.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC -999.9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 ATOT COLUMN 1 PIC -ZZ9.9 SUM WS-AMT.
       RD  RPT2
           CONTROLS ARE FINAL.
       01  DET2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05 COLUMN 1 PIC -999.9 SOURCE WS-AMT.
       01  TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05 BTOT COLUMN 1 PIC -ZZ9.9 SUM ATOT OF RPT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RFIL.
           INITIATE RPT RPT2.
           GENERATE DET.
           GENERATE DET2.
           TERMINATE RPT2.
           TERMINATE RPT.
           CLOSE RFIL.
           DISPLAY "DONE".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_19_3-2
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.19.3 SR2 (THE SUM CLAUSE). A refusal: the rule
      *> forbids line 21 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2046 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 draft triage
      *> (witnesses-85k): a draft that still mismatched in rerun-85g,
      *> corrected from the rule's text and run to MATCH by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMUPON.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(5) SUM WS-AMT UPON CFG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5474_upon_detail_of_another_report
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5474. §1985:XIII.3.19.3 SR2: "Data-name-1 must be
      *> the name of a detail report group described in the same report
      *> as the control footing report group in which the SUM clause
      *> appears." DET2 is a detail of RPT2 and the footing is RPT's, so
      *> UPON DET2 OF RPT2 is refused at 85 (COBOL2046). COBOL-2002's
      *> report-name qualifier admits it (kb/Work PB1294); the accepted
      *> twin is pb5474_upon_own_report_detail.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5474C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5474C.
           SELECT RPT-FILE2 ASSIGN TO PB5474D.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  RPT-FILE2
           REPORT IS RPT2.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(5) SUM WS-AMT UPON DET2 OF RPT2.
       RD  RPT2
           CONTROL IS FINAL.
       01  DET2 TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CF2 TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(5) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT-FILE2.
           INITIATE RPT RPT2.
           GENERATE DET.
           GENERATE DET2.
           TERMINATE RPT RPT2.
           CLOSE RPT-FILE RPT-FILE2.
           STOP RUN.
      *>--- test
      *> id: pb5474_upon_own_report_detail
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5474. §1985:XIII.3.19.3 SR2: "Data-name-1 must be
      *> the name of a detail report group described in the same report
      *> as the control footing report group in which the SUM clause
      *> appears." RPT's footing sums WS-AMT UPON DET, a detail of RPT,
      *> so it totals the two GENERATEs of DET (5 + 5 = 10) and not the
      *> GENERATE of RPT2's DET2. Each sum counter is moved to a
      *> PIC 9(5) item between the GENERATEs and TERMINATE: TOT holds
      *> 10 (two GENERATEs of DET) and TOT2 holds 5 (one of DET2). The
      *> negative twin names a detail of another report
      *> (wiseowl/diagnostics/pb5474_upon_detail_of_another_report).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5474A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5474A.
           SELECT RPT-FILE2 ASSIGN TO PB5474B.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 5 CHARACTERS
           REPORT IS RPT.
       FD  RPT-FILE2
           RECORD CONTAINS 5 CHARACTERS
           REPORT IS RPT2.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       01  WS-OUT PIC 9(5).
       01  WS-OUT-E PIC ZZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT COLUMN 1 PIC 9(5) SUM WS-AMT UPON DET.
       RD  RPT2
           CONTROL IS FINAL.
       01  DET2 TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CF2 TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT2 COLUMN 1 PIC 9(5) SUM WS-AMT UPON DET2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT-FILE2.
           INITIATE RPT RPT2.
           GENERATE DET.
           GENERATE DET.
           GENERATE DET2.
           MOVE TOT TO WS-OUT.
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E.
           MOVE TOT2 TO WS-OUT.
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E.
           TERMINATE RPT RPT2.
           CLOSE RPT-FILE RPT-FILE2.
           EXIT PROGRAM.
       END PROGRAM PB5474A.
      *>--- test
      *> id: pb5474_upon_shared_detail_name_ambiguous
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5474, review R1-1. DET is a detail of both RPT and
      *> RPT2, so the unqualified UPON DET is a nonunique name:
      *> "uniqueness must be established through a sequence of
      *> qualifiers which precludes any ambiguity of reference"
      *> (§1985:IV.4.3.8.1 SRL2.1). §1985:XIII.3.19.3 SR2 restricts what
      *> the name may denote, it does not make it unique: refused at
      *> every edition (COBOL1920).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5474E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5474E.
           SELECT RPT-FILE2 ASSIGN TO PB5474F.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 5 CHARACTERS
           REPORT IS RPT.
       FD  RPT-FILE2
           RECORD CONTAINS 5 CHARACTERS
           REPORT IS RPT2.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT COLUMN 1 PIC 9(5) SUM WS-AMT UPON DET.
       RD  RPT2
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT-FILE2.
           INITIATE RPT RPT2.
           GENERATE DET OF RPT.
           TERMINATE RPT RPT2.
           CLOSE RPT-FILE RPT-FILE2.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: pb5524_upon_ambiguous_detail_other_report_first
      *> rules: [1985-SR-XIII.3.19.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB5524. DET is a detail of both RPT and RPT2, the SUM
      *> of RPT2's control footing says UPON DET, and RPT is declared
      *> first. The name is nonunique: "uniqueness must be established
      *> through a sequence of qualifiers which precludes any ambiguity
      *> of reference" (§1985:IV.4.3.8.1 SRL2.1), so COBOL1920 is the
      *> refusal, once. Binding the ambiguity's first candidate (RPT's
      *> DET) added a cascading COBOL2046 about another report. And
      *> the hint suggested "DET OF RPT", the other report's detail,
      *> which SR2 refuses at 85: it asks for a detail "described in
      *> the same report as the control footing report group in which
      *> the SUM clause appears" (§1985:XIII.3.19.3 SR2), and allows a
      *> report-name qualifier ("Data-name-1 may be qualified by a
      *> report-name"). The hint names the control footing's own
      *> report: 'DET OF RPT2'.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5524E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PB5524E.
           SELECT RPT-FILE2 ASSIGN TO PB5524F.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           RECORD CONTAINS 5 CHARACTERS
           REPORT IS RPT.
       FD  RPT-FILE2
           RECORD CONTAINS 5 CHARACTERS
           REPORT IS RPT2.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       RD  RPT2
           CONTROL IS FINAL.
       01  DET TYPE IS DETAIL.
           05  LINE PLUS 1.
               10  COLUMN 1 PIC 9(3) SOURCE WS-AMT.
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           05  LINE PLUS 1.
               10  TOT COLUMN 1 PIC 9(5) SUM WS-AMT UPON DET.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT-FILE2.
           INITIATE RPT RPT2.
           GENERATE DET OF RPT2.
           TERMINATE RPT RPT2.
           CLOSE RPT-FILE RPT-FILE2.
           DISPLAY "RAN".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XIII_3_19_3-3
      *> rules: [1985-SR-XIII.3.19.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.19.3 SR3 (THE SUM CLAUSE). A refusal: the rule
      *> forbids line 18 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6763 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUMT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFILE ASSIGN TO PRTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  W-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE W-AMT.
           05  COLUMN 10 PIC 9(5) SUM W-AMT.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RFILE.
           INITIATE RPT.
           GENERATE DL.
           TERMINATE RPT.
           CLOSE RFILE.
           STOP RUN.
