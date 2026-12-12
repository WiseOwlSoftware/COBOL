      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5253_sum_counter_of_another_report
      *> rules: [SR-13.18.54.3-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5253. §2023:13.18.54.3 SR4g (from §2002:13.16.52.2
      *> SR3 g)): "If data-name-1 specifies an entry in a different
      *> report description, there are no restrictions on the
      *> combinations of report types of each report group." RPT2's
      *> control footing may therefore SUM the counter ATOT of RPT, and
      *> the program translates and runs; at 85 the same SUM clause is
      *> refused (pb5253_sum_counter_of_another_report_refused_at_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5253A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFIL ASSIGN TO PB5253AR.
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
           GOBACK.
       END PROGRAM PB5253A.
      *>--- test
      *> id: pb482_sum_addend_written_reference_85
      *> rules: [SR-13.18.54.3-5, SR-13.18.54.3-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO 13.18.54.3 SR1: "Each data-name-1, identifier-1 or arithmetic-expression-1 is an addend. The whole
      *> clause is referred to as a SUM clause even though the SUM keyword may appear more than once."
      *> ISO 13.18.54.3 SR5: "If the addend is identifier-1, it shall specify a numeric data item not defined in
      *> the report section."  An IDENTIFIER is 8.4.3.1.2 Format 2, qualified-data-name-with-subscripts, so a
      *> SUBSCRIPT is part of the addend's written reference - and a subscript may be an integer literal, an
      *> index-name or an arithmetic expression (8.4.2.3), none of which has a value in the data division.
      *> ISO 13.18.54.4 GR1: "Each entry containing a SUM clause establishes an independent sum counter" - ONE
      *> counter per ENTRY, however many times the SUM keyword appears.
      *> ISO 13.18.54.4 GR7 c): with no UPON phrase the addend is added "whenever any GENERATE statement is
      *> executed for the current report" (c 1); with an UPON phrase, "whenever any GENERATE statement is
      *> executed for a detail referenced by the UPON phrase" (c 2) - so the phrase belongs to ITS SUM group.
      *> ISO 13.18.54.4 GR9: "If the SUM clause specifies more than one addend, the result is the same as when
      *> all the addends were summed separately according to the above rules and the results added together."
      *> ISO 8.3.2.4.3: "uppercase words that are not underlined are called optional words and may be specified
      *> at the user's option with no effect on the semantics of the format" - and the printed general format
      *> (13.18.54.2, PDF p487) underlines SUM, UPON, RESET and FINAL and leaves OF plain, so SUM OF is legal.
      *>
      *> THE POINT OF THIS PROGRAM.  Every addend below is a SUBSCRIPTED reference into one WORKING-STORAGE
      *> table, written five ways, and one entry writes the SUM keyword TWICE with a different UPON list each
      *> time.  Before kb/Work PB482 the binder captured an addend with the FILE STATUS key helper - base word
      *> plus IN/OF qualifiers, subscript dropped on the floor - so every column here either ABORTED the process
      *> at the first GENERATE ("SUM addend not resolvable to storage") or, for the two-SUM entry, silently
      *> discarded all but the last SUM group.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT.  WS-CELL holds 11, 22, 33; IX is SET TO 2 and WS-K is 1, so all
      *> three of WS-CELL(2), WS-CELL(IX) and WS-CELL(WS-K + 1) are the SAME item, value 22.  Three GENERATE
      *> statements are executed - DET-A, DET-B, DET-A - and none of columns 1, 5 and 9 carries an UPON phrase,
      *> so GR7 c) 1) adds on each of the three: 22 * 3 = 066 in each.  Column 13 writes two SUM groups:
      *> WS-CELL(1) = 11 UPON DET-A fires on the two GENERATE DET-A statements (22) and WS-CELL(3) = 33 UPON
      *> DET-B fires on the one GENERATE DET-B (33), and GR1 puts both into the ONE counter of that entry:
      *> 22 + 33 = 055.  Column 17 has three addends in one group, GR9: (11 + 22 + 33) * 3 = 198.  No RESET
      *> phrase is written, so GR2 resets each counter at the end of the group it is printed in - the CONTROL
      *> FOOTING FINAL, produced once by TERMINATE (14.9.46.4 GR2) - and the printed values are the totals over
      *> the whole report.  The detail lines carry no digits, so the report file's digits, in file order, are
      *> exactly the footing line: 066 066 066 055 198.
      *>
      *> HOW IT IS WITNESSED AT COBOL-85.  ORGANIZATION IS LINE SEQUENTIAL is a COBOL-2023 introduction and a
      *> sum counter's own data-name is not yet referable from the procedure division, so the report file is
      *> read back one character per record - the pb523_linage_margins_on_the_medium_85 precedent - and every
      *> character that passes the 8.8.4.4 NUMERIC class test is appended to a buffer.  Expected:
      *> DIGITS=066066066055198     and NDIG=15.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB482SUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb482sum.rpt".
           SELECT RDR ASSIGN TO "pb482sum.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R-1.
       FD RDR.
       01 R-CHAR PIC X.
       WORKING-STORAGE SECTION.
       01 WS-TAB.
          05 WS-CELL PIC 99 OCCURS 3 TIMES INDEXED BY IX.
       01 WS-K      PIC 9    VALUE 1.
       01 EOF-SW    PIC 9    VALUE 0.
       01 NDIG      PIC 99   VALUE 0.
       01 DIGIT-BUF PIC X(20) VALUE SPACES.
       REPORT SECTION.
       RD R-1 CONTROL IS FINAL
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 25.
       01 DET-A TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "A=".
       01 DET-B TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) VALUE "B=".
       01 CFT TYPE CF FINAL LINE PLUS 1.
          02 COLUMN 1  PIC 999 SUM WS-CELL(2).
          02 COLUMN 5  PIC 999 SUM WS-CELL(IX).
          02 COLUMN 9  PIC 999 SUM WS-CELL(WS-K + 1).
          02 COLUMN 13 PIC 999 SUM OF WS-CELL(1) UPON DET-A
                               SUM OF WS-CELL(3) UPON DET-B.
          02 COLUMN 17 PIC 999 SUM WS-CELL(1) WS-CELL(2) WS-CELL(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 11 TO WS-CELL(1).
           MOVE 22 TO WS-CELL(2).
           MOVE 33 TO WS-CELL(3).
           SET IX TO 2.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DET-A.
           GENERATE DET-B.
           GENERATE DET-A.
           TERMINATE R-1.
           CLOSE PRT.
           OPEN INPUT RDR.
           PERFORM UNTIL EOF-SW = 1
               READ RDR
                   AT END MOVE 1 TO EOF-SW
                   NOT AT END
                       IF R-CHAR IS NUMERIC
                           ADD 1 TO NDIG
                           MOVE R-CHAR TO DIGIT-BUF(NDIG:1)
                       END-IF
               END-READ
           END-PERFORM.
           CLOSE RDR.
           DISPLAY "DIGITS=" DIGIT-BUF.
           DISPLAY "NDIG=" NDIG.
           GOBACK.
       END PROGRAM PB482SUM.
      *>--- test
      *> id: pb5090-sum-upon-non-detail-position
      *> rules: [SR-13.18.54.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5090 - 1985:XIII.3.19.3 SR2: "Data-name-1 must be the name of a detail report group described in the same report as the
      *> control footing report group in which the SUM clause appears." (cite.py: OK; 2023:13.18.54.3 SR7 says the same). CFG is a control
      *> footing, not a detail. The refusal stands at the UPON operand that names it, never at the RD entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5090C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5090C.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROL IS FINAL.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 999 SOURCE WS-AMT.
       01  CFG TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(5) SUM WS-AMT UPON CFG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5775-upon-homonym
      *> rules: [SR-13.18.54.3-7]
      *> portable: unverified
      *>---
      *> kb/Work PB5775, PB5932 (listing step 6b-5 review R1-1).
      *> §2023:8.4.2.2.3 SR1: "uniqueness shall be established through a
      *> sequence of qualifiers that precludes any ambiguity of
      *> reference". Working-Storage DA and the detail DA are two
      *> declarations of one user-defined name, and the SUM clause's
      *> UPON DA names it unqualified: refused at every edition
      *> (§1985:IV.4.3.8.1 SRL2.1 below 2002); UPON DA OF R-1 is the
      *> detail.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5775U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "pb5775u.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  DA        PIC 9 VALUE 1.
       01  K         PIC 9 VALUE 1.
       01  AMT       PIC 99 VALUE 5.
       REPORT SECTION.
       RD  R-1 CONTROLS ARE K.
       01  DA TYPE DETAIL.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC 99 SOURCE AMT.
       01  TYPE CONTROL FOOTING K.
           05 LINE PLUS 1.
              10 COLUMN 1 PIC 999 SUM AMT UPON DA.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE
           INITIATE R-1
           GENERATE DA OF R-1
           TERMINATE R-1
           CLOSE RPT-FILE
           DISPLAY "RAN"
           STOP RUN.
      *>--- test
      *> id: pb5079-reset-higher-control
      *> rules: [SR-13.18.54.3-8]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5079 - the legal side of the RESET level rule: FINAL is the highest control, so RESET ON FINAL in the control
      *> footing for WS-A resets on a higher level than the footing's own (1985:XIII.3.19.3 SR4; 2023:13.18.54.3 SR8).
      *> conformance:pb5079-reset-lower-control is the refused side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079CL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079CL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC X VALUE "A".
       01  WS-B   PIC X VALUE "B".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-A WS-B.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-A LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(5) SUM WS-AMT RESET ON FINAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB5079CL.
      *>--- test
      *> id: pb5079-reset-lower-control
      *> rules: [SR-13.18.54.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 - 1985:XIII.3.19.3 SR4: "Data-name-2 must not be a lower level control than the associated control for the report
      *> group in which the RESET phrase appears." (cite.py: OK). CONTROLS ARE FINAL WS-A WS-B makes WS-B the lower level, so RESET ON WS-B
      *> in the control footing for WS-A is the forbidden one. 2023:13.18.54.3 SR8: "If the current report group is a control footing, its
      *> level of control shall be a lower level than that of data-name-3", so every edition refuses it. RESET ON FINAL is legal.
      *> conformance:pb5079-reset-higher-control is the legal side.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079CN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079CN.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC X VALUE "A".
       01  WS-B   PIC X VALUE "B".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-A WS-B.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-A LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(5) SUM WS-AMT RESET ON WS-B.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-reset-own-control
      *> rules: [SR-13.18.54.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5079 review R1-2 - RESET ON the control of the footing that holds the SUM: legal at COBOL-85 (1985:XIII.3.19.3 SR4 refuses
      *> only a LOWER level control), refused at COBOL-2002 and later (2023:13.18.54.3 SR8: the footing's level shall be lower than data-name-3's).
      *> conformance:pb5079-reset-own-control-legal is the legal side at COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079OR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079OR.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC X VALUE "A".
       01  WS-B   PIC X VALUE "B".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-A WS-B.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-A LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(5) SUM WS-AMT RESET ON WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5079-reset-own-control-legal
      *> rules: [SR-13.18.54.3-8]
      *> accept: [85]
      *>---
      *> kb/Work PB5079 review R1-2 - RESET ON the control of the footing that holds the SUM: legal at COBOL-85 (1985:XIII.3.19.3 SR4 refuses
      *> only a LOWER level control), refused at COBOL-2002 and later (2023:13.18.54.3 SR8: the footing's level shall be lower than data-name-3's).
      *> conformance:pb5079-reset-own-control is the refused side at COBOL-2002 and later.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5079OL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5079OL.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-A   PIC X VALUE "A".
       01  WS-B   PIC X VALUE "B".
       01  WS-AMT PIC 9(3) VALUE 5.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-A WS-B.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "DATA".
       01  TYPE IS CONTROL FOOTING WS-A LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC 9(5) SUM WS-AMT RESET ON WS-A.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           EXIT PROGRAM.
       END PROGRAM PB5079OL.
      *>--- test
      *> id: pb5423_reset_on_qualified_control
      *> rules: [SR-13.18.54.3-8, SR-13.18.57.3-10, SR-8.4.2.2.3-2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5423 - the CONTROL clause names WS-A qualified (WS-A OF G1); the TYPE CF operand and the
      *> RESET ON operand name it unqualified. Both were refused COBOL0899, the operands compared as written.
      *>
      *> RULES (cite.py --check, all OK):
      *> 13.18.54.3 SR8: "Data-name-3 or FINAL shall be an operand of the CONTROL clause of the current report
      *> description." 13.18.57.3 SR10: each data-name-1 "shall be the same as one of the operands of the CONTROL
      *> clause". 8.4.2.2.3 SR2: "if there is more than one combination of qualifiers that ensures uniqueness, then
      *> any such set may be used": WS-A is unique, so WS-A and WS-A OF G1 name one operand.
      *> 1985:XIII.3.19.3 SR4: "Data-name-2 must be one of the data-names specified in the CONTROL clause for this
      *> report."
      *>
      *> DERIVATION. WS-AMT is 5 at every GENERATE. A GENERATE first produces the control footings of a break, minor
      *> first, then adds to the sum counters. B-SUM (the WS-B footing) resets only on a WS-A break; A-SUM resets
      *> on its own. G1 A,B: [A B]; B=5 A=5. G2 A,C: WS-B break [B:   005] (no reset), [A C]; B=10 A=10. G3 X,C:
      *> WS-A break [B:   010] [A:   010], both reset, [X C]; B=5 A=5. G4 X,D: [B:   005], [X D]; B=10 A=10.
      *> TERMINATE: [B:   010] [A:   010]. All-space lines are skipped.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5423RQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "pb5423rq.txt".
           SELECT CHK ASSIGN TO "pb5423rq.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-Q.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  G1.
           05  WS-A    PIC X     VALUE "A".
           05  WS-B    PIC X     VALUE "B".
       01  WS-AMT  PIC 9(3)  VALUE 5.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(12) VALUE SPACES.
       REPORT SECTION.
       RD  R-Q
           CONTROLS ARE FINAL WS-A OF G1 WS-B.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-A.
           05  COLUMN 3 PIC X SOURCE WS-B.
       01  TYPE CONTROL FOOTING WS-B LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "B:".
           05  COLUMN 6 PIC 9(3) SUM WS-AMT RESET ON WS-A.
       01  TYPE CONTROL FOOTING WS-A LINE PLUS 1.
           05  COLUMN 1 PIC X(2) VALUE "A:".
           05  COLUMN 6 PIC 9(3) SUM WS-AMT.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-Q.
           GENERATE DL.
           MOVE "C" TO WS-B.
           GENERATE DL.
           MOVE "X" TO WS-A.
           GENERATE DL.
           MOVE "D" TO WS-B.
           GENERATE DL.
           TERMINATE R-Q.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB5423RQ.
      *>--- test
      *> id: pb5652-report-sum-unprefixed-sr9
      *> rules: [SR-13.18.54.3-9]
      *>---
      *> kb/Work PB5652 - §2023:13.18.54.3 SR9: "Within a report description
      *> entry, if the keyword SUM is preceded by the keyword FUNCTION, SUM
      *> is a reference to the SUM intrinsic function. Otherwise, SUM refers
      *> to the report writer SUM clause" - even with REPOSITORY FUNCTION SUM
      *> INTRINSIC.  So from 2014 (§2014:13.18.54.2 SR9) the bare SUM after
      *> the '+' is the SUM clause written where the SOURCE operand still owes
      *> a term, and the entry is refused (COBOL7933).  COBOL 2002 has no SR9:
      *> there the same source is the function (g2sum07, §2002:12.2.7.3 GR13).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5652SUMSR9.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION SUM INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb5652sumsr9.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA      PIC 9(3)  VALUE 1.
       01  WB      PIC 9(3)  VALUE 10.
       01  WC      PIC 9(3)  VALUE 100.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(4) SOURCE WA + SUM(WB WC).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb924_report_sum_paren_addend
      *> rules: [SR-13.18.54.3-9]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> A PARENTHESISED-FIRST SUM ADDEND (kb/Work PB924).  ISO 13.18.54.3
      *> SR9: "Within a report description entry, if the keyword SUM is
      *> preceded by the keyword FUNCTION, SUM is a reference to the SUM
      *> intrinsic function.  Otherwise, SUM refers to the report writer
      *> SUM clause" - so a '(' after a bare SUM here can only open a
      *> parenthesised arithmetic-expression-1 addend (13.18.54.2).  The
      *> lexer captured it as a function argument list (SUM is a keyword-
      *> omitted intrinsic name elsewhere), and `SUM (WS-K * WS-M)` died at
      *> the token INSIDE the parentheses while `SUM WS-K * WS-M` compiled.
      *>
      *> DERIVATION.  WS-K = 10, WS-M = 3.  One GENERATE, so each addend
      *> is accumulated once (13.18.54.4 GR7 c 1) into a zeroed counter:
      *>   COLUMN 1  SUM (WS-K * WS-M)       - 30                 => 0030
      *>   COLUMN 7  SUM OF (WS-K + 1) * WS-M - 11 * 3            => 0033
      *>   COLUMN 13 SUM (WS-K) WS-M          - GR9: two addends,
      *>                                        10 + 3            => 0013
      *>   COLUMN 19 SUM WS-K * WS-M          - the unparenthesised
      *>                                        control           => 0030
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB924RSP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb924rsp.txt".
           SELECT CHK ASSIGN TO "pb924rsp.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-SP.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-K    PIC 99    VALUE 10.
       01  WS-M    PIC 99    VALUE 3.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R-SP CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  CFG TYPE IS CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  COLUMN 1  PIC 9999 SUM (WS-K * WS-M).
               03  COLUMN 7  PIC 9999 SUM OF (WS-K + 1) * WS-M.
               03  COLUMN 13 PIC 9999 SUM (WS-K) WS-M.
               03  COLUMN 19 PIC 9999 SUM WS-K * WS-M.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-SP.
           GENERATE DET.
           TERMINATE R-SP.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
           GOBACK.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB924RSP.
