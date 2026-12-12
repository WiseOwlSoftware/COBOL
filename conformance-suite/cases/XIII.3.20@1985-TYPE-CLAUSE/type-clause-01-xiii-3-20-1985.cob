      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb5573-type-control-ref-mod-85
      *> rules: [1985-FMT-XIII.3.20.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5573. The TYPE clause's CONTROL HEADING operand is data-name-1 of its
      *> general format, and §1985:III.2 says a 'data-name' "must not be
      *> reference-modified, subscripted, or qualified unless specifically permitted by
      *> the rules of the format"; reference modification of the operand is permitted
      *> from ISO/IEC 1989:2002 (13.16.55.2 SR10). The operand here is qualified and
      *> reference-modified, WS-KEY OF WS-REC (1:1), as is the CONTROL operand it must
      *> match. Expected: COBOL0900 at 85 at the TYPE CH operand (the CONTROL operand's
      *> refusal is the sibling test pb5573-control-clause-ref-mod-85). Fails if the TYPE
      *> clause's operand is not asked, or a modifier on a qualifier is not seen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5573TC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT-FILE ASSIGN TO P5573TC.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT-FILE REPORT IS RPT-ONE.
       WORKING-STORAGE SECTION.
       01  WS-REC.
           02  WS-KEY          PIC 9 VALUE 1.
       01  WS-OTHER.
           02  WS-KEY          PIC 9 VALUE 1.
       REPORT SECTION.
       RD  RPT-ONE CONTROLS ARE WS-KEY OF WS-REC (1:1)
           PAGE LIMIT IS 30 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 20 FOOTING 24.
       01  TYPE CH WS-KEY OF WS-REC (1:1) LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHK".
       01  G-DE TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT-FILE.
           INITIATE RPT-ONE.
           GENERATE G-DE.
           MOVE 2 TO WS-KEY OF WS-REC.
           GENERATE G-DE.
           TERMINATE RPT-ONE.
           CLOSE PRT-FILE.
           STOP RUN.
      *>--- test
      *> id: pb5910-type-operand-qualified-85
      *> rules: [1985-FMT-XIII.3.20.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5910. The TYPE clause's CONTROL HEADING / CONTROL FOOTING operands
      *>   are data-name-1 and data-name-2 of its general format, and §1985:III.2
      *>   says a 'data-name' "must not be reference-modified, subscripted, or
      *>   qualified unless specifically permitted by the rules of the format". The
      *>   printed TYPE clause (folio XIII-55) has no such permission; its SR4 asks
      *>   only that the operand "must be specified in the CONTROL clause of the
      *>   corresponding report description entry". ISO/IEC 1989:2002 13.16.55.2
      *>   SR10 first permits it: "Data-name-1 and data-name-2 may be qualified and
      *>   reference modified". The CONTROL operand is plain WS-KEY; the CH operand is
      *>   qualified with OF and the CF operand with IN. Expected: COBOL0900 at 85 at
      *>   each qualified TYPE operand. Fails if the TYPE operand's qualifier is not
      *>   asked at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5910Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5910Q.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          02 WS-KEY PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROL IS WS-KEY.
       01 CH1 TYPE CH WS-KEY OF WS-GRP LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH1".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-KEY.
       01 CF1 TYPE CF WS-KEY IN WS-GRP LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CF1".
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5910-type-operand-ref-mod-85
      *> rules: [1985-FMT-XIII.3.20.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5910. §1985:III.2: a 'data-name' "must not be reference-modified,
      *>   subscripted, or qualified unless specifically permitted by the rules of
      *>   the format"; ISO/IEC 1989:2002 13.16.55.2 SR10 first permits the TYPE
      *>   operand's reference modification. The operands are unqualified, so only
      *>   the modifier is asked: CONTROL IS WS-KEY (1:1) and TYPE CH WS-KEY (1:1),
      *>   the same operand as SR4 asks. Expected: COBOL0900 at 85 at the TYPE CH
      *>   operand (the CONTROL operand's refusal is pb5573-control-clause-ref-mod-85;
      *>   the qualified spelling is pb5573-type-control-ref-mod-85). Fails if an
      *>   unqualified reference-modified TYPE operand is not asked at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5910R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5910R.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          02 WS-KEY PIC X(2) VALUE "AB".
       REPORT SECTION.
       RD R1 CONTROL IS WS-KEY (1:1).
       01 CH1 TYPE CH WS-KEY (1:1) LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH1".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC X(2) SOURCE WS-KEY.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: pb5910-type-operand-subscripted-85
      *> rules: [1985-FMT-XIII.3.20.2]
      *> portable: unverified
      *>---
      *> kb/Work PB5910. §1985:III.2: a 'data-name' "must not be reference-modified,
      *>   subscripted, or qualified unless specifically permitted by the rules of
      *>   the format", and no 1985 rule permits a subscripted control name. The
      *>   CONTROL operand is plain WS-KEY; the CH operand is WS-KEY (1). Expected:
      *>   COBOL0899 at the TYPE CH operand, the refusal every edition gives a
      *>   subscripted TYPE operand (no edition permits it). Fails if the subscripted
      *>   TYPE operand is accepted at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5910S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB5910S.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-GRP.
          02 WS-KEY PIC 9 VALUE 1.
       REPORT SECTION.
       RD R1 CONTROL IS WS-KEY.
       01 CH1 TYPE CH WS-KEY (1) LINE PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "CH1".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 1 PIC 9 SOURCE WS-KEY.
       PROCEDURE DIVISION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
      *>--- test
      *> id: g85_f29_04
      *> rules: [1985-GR-XIII.3.20.4-1, 1985-GR-XIII.3.20.4-5, 1985-GR-XIII.3.20.4-9, 1985-GR-XIII.3.20.4-11]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR1 - detail groups are processed as a
      *>   direct result of GENERATE; every other type is processed
      *>   automatically. Pinned by "INITIATED" being the first line
      *>   (INITIATE processes no group) and by RH, CH, CF and RF
      *>   running with no statement naming them.
      *> §1985:XIII.3.20.4 GR5 - the DETAIL group is processed when a
      *>   corresponding GENERATE is executed: one U-DE line per
      *>   GENERATE.
      *> §1985:XIII.3.20.4 GR9 - non-detail groups: a. the USE BEFORE
      *>   REPORTING procedure runs; b. after SUPPRESS nothing more
      *>   (CH FINAL's USE suppresses it: U-CHF is shown, no CHF line
      *>   is printed); c. otherwise it is presented (RH, CHK and RF
      *>   lines; the CFK and CFF lines are control footings,
      *>   presented by §1985:XIII.3.20.4 GR10e, not GR9).
      *> §1985:XIII.3.20.4 GR11 - detail processing: a. subtotalling;
      *>   b. the USE procedure; c. SUPPRESS ends it; d. a GENERATE
      *>   report-name ends it; e. otherwise presented. The second
      *>   GENERATE DE-G is suppressed in its USE (no "DE 2" line),
      *>   and GENERATE RPT (one detail group, so 11a-11e apply as
      *>   though GENERATE DE-G) runs U-DE but prints no "DE 4" line.
      *>   Both still subtotal (11a precedes 11b), so the first CFK
      *>   sum is 1 + 2 + 4 = 7.
      *> DERIVATION of the run (unpaged, every LINE PLUS 1, so the
      *> printed lines are consecutive; SUPPRESS leaves LINE-COUNTER
      *> alone, §1985:XIII.3.5.6 GR5):
      *>   GENERATE DE-G (K=1,V=1), first: U-RH, U-CHF, U-CHK, U-DE
      *>     (§1985:XIII.4.3.4 GR5) -> lines RH, CHK, DE 1
      *>   GENERATE DE-G (V=2, suppressed): U-DE
      *>   GENERATE RPT (V=4): U-DE
      *>   GENERATE DE-G (K=2,V=8): U-CFK 07, U-CHK, U-DE
      *>     -> lines CFK 07, CHK, DE 8
      *>   TERMINATE: U-CFK 08, U-RF -> lines CFK 08, CFF, RF
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2904.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f2904.txt".
           SELECT CHK ASSIGN TO "g85f2904.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  CHK.
       01  CHK-REC         PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K            PIC X     VALUE "1".
       01  WS-V            PIC 9     VALUE 0.
       01  WS-SUP          PIC X     VALUE "N".
       01  WS-N            PIC 99    VALUE 0.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-I            PIC 99    VALUE 0.
       01  WS-LN           PIC 99    VALUE 0.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-V-E PIC X.
       01  WS-N-E PIC Z9.
       01  WS-LN-E PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROLS ARE FINAL WS-K.
       01  RH-G TYPE REPORT HEADING LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  CHF-G TYPE CONTROL HEADING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHF".
       01  CHK-G TYPE CH WS-K LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHK".
       01  DE-G TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
           02  COLUMN 4 PIC 9 SOURCE WS-V.
       01  CFK-G TYPE CF WS-K LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFK".
           02  TK COLUMN 5 PIC 99 SUM WS-V.
       01  CFF-G TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFF".
       01  RF-G TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH SECTION.
           USE BEFORE REPORTING RH-G.
       U-RH-P.
           DISPLAY "U-RH".
       U-CHF SECTION.
           USE BEFORE REPORTING CHF-G.
       U-CHF-P.
           DISPLAY "U-CHF".
           SUPPRESS PRINTING.
       U-CHK SECTION.
           USE BEFORE REPORTING CHK-G.
       U-CHK-P.
           DISPLAY "U-CHK".
       U-DE SECTION.
           USE BEFORE REPORTING DE-G.
       U-DE-P.
           MOVE WS-V TO WS-V-E
           DISPLAY "U-DE " WS-V-E.
           IF WS-SUP = "Y"
               SUPPRESS PRINTING
           END-IF.
       U-CFK SECTION.
           USE BEFORE REPORTING CFK-G.
       U-CFK-P.
           MOVE TK TO WS-N.
           MOVE WS-N TO WS-N-E
           DISPLAY "U-CFK " WS-N-E.
       U-RF SECTION.
           USE BEFORE REPORTING RF-G.
       U-RF-P.
           DISPLAY "U-RF".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           DISPLAY "INITIATED".
           MOVE 1 TO WS-V.
           GENERATE DE-G.
           MOVE 2 TO WS-V.
           MOVE "Y" TO WS-SUP.
           GENERATE DE-G.
           MOVE "N" TO WS-SUP.
           MOVE 4 TO WS-V.
           GENERATE RPT.
           MOVE "2" TO WS-K.
           MOVE 8 TO WS-V.
           GENERATE DE-G.
           TERMINATE RPT.
           CLOSE PRT.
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
           IF CHK-REC = SYM-LF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR AND CHK-REC NOT = SYM-FF
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           MOVE WS-LN TO WS-LN-E
           DISPLAY "LINE " WS-LN-E " [" WS-LINE(1:6) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G85F2904.
      *>--- test
      *> id: 1985-GR-XIII_3_20_4-10
      *> rules: [1985-GR-XIII.3.20.4-10]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR10 (THE TYPE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CFSTEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "CFSTEP.RPT".
           SELECT IN-FILE ASSIGN TO "CFSTEP.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K PIC X VALUE "A".
       01  WS-A PIC 99 VALUE 0.
       01  WS-B PIC 99 VALUE 0.
       01  V1 PIC 999.
       01  V2 PIC 999.
       01  V3 PIC 9999.
       01  V4 PIC 9999.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LEN PIC 99 VALUE 0.
       01  V1-E PIC ZZ9.
       01  V2-E PIC ZZ9.
       01  V3-E PIC ZZZ9.
       01  V4-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE FINAL WS-K.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-K.
           05  COLUMN 3 PIC 99 SOURCE WS-A.
           05  COLUMN 6 PIC 99 SOURCE WS-B.
       01  CFK TYPE IS CONTROL FOOTING WS-K LINE PLUS 1.
           05  S1 COLUMN 1 PIC 999 SUM WS-A.
           05  S2 COLUMN 5 PIC 999 SUM WS-B.
           05  XS COLUMN 9 PIC 9999 SUM S1 S2.
       01  CFF TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  FS COLUMN 1 PIC 9999 SUM S1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFK-USE SECTION.
           USE BEFORE REPORTING CFK.
       CFK-PARA.
           MOVE S1 TO V1.
           MOVE S2 TO V2.
           MOVE XS TO V3.
           MOVE FS TO V4.
           MOVE V1 TO V1-E
           MOVE V2 TO V2-E
           MOVE V3 TO V3-E
           MOVE V4 TO V4-E
           DISPLAY "USE " V1-E " " V2-E " " V3-E " " V4-E.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-A.
           MOVE 2 TO WS-B.
           GENERATE DL.
           MOVE 3 TO WS-A.
           MOVE 4 TO WS-B.
           GENERATE DL.
           MOVE "B" TO WS-K.
           MOVE 5 TO WS-A.
           MOVE 6 TO WS-B.
           GENERATE DL.
           MOVE S1 TO V1.
           MOVE V1 TO V1-E
           DISPLAY "AFTER " V1-E.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM READ-PARA UNTIL WS-EOF = "Y".
           PERFORM SHOW-PARA.
           CLOSE IN-FILE.
           EXIT PROGRAM.
       READ-PARA.
           READ IN-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF IN-CH < SPACE
                   PERFORM SHOW-PARA
               ELSE
                   ADD 1 TO WS-LEN
                   MOVE IN-CH TO WS-LINE (WS-LEN:1).
       SHOW-PARA.
           IF WS-LEN > 0
               DISPLAY WS-LINE
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-LEN.
       END PROGRAM CFSTEP.
      *>--- test
      *> id: 1985-GR-XIII_3_20_4-11
      *> rules: [1985-GR-XIII.3.20.4-11]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR11 (THE TYPE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWGR11.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTFILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  PRTFILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9(3) VALUE 0.
       01  WS-TOT PIC 9(4) VALUE 0.
       01  WS-TOT-E PIC ZZZ9.
       REPORT SECTION.
       RD  RPT
           CONTROL IS FINAL.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC 9(3) SOURCE WS-N.
       01  TYPE IS CONTROL FOOTING FINAL LINE PLUS 1.
           05  TOT COLUMN 1 PIC 9(4) SUM WS-N.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PRTFILE.
           INITIATE RPT.
           MOVE 5 TO WS-N.
           GENERATE RPT.
           MOVE 7 TO WS-N.
           GENERATE RPT.
           MOVE TOT TO WS-TOT.
           MOVE WS-TOT TO WS-TOT-E
           DISPLAY WS-TOT-E.
           TERMINATE RPT.
           CLOSE PRTFILE.
           EXIT PROGRAM.
       END PROGRAM RWGR11.
      *>--- test
      *> id: g85_f29_06
      *> rules: [1985-GR-XIII.3.20.4-12]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR12 - while processing a detail group the
      *> RWCS "may have to interrupt the processing of that body group
      *> after determining that the body group is to be presented, and
      *> execute a page advance (and process page footing and page
      *> heading report groups) before actually presenting the body
      *> group." The detail's USE procedure runs first (GR11b: it is
      *> part of determining whether the group is presented), then the
      *> page footing, the page advance, the page heading, and only
      *> then the detail is presented on the new page.
      *> DERIVATION. PAGE LIMIT 12 HEADING 1 FIRST DETAIL 3 LAST
      *> DETAIL 8 FOOTING 10; PH LINE 1, PF LINE 11, DE LINE PLUS 2.
      *>   GENERATE 1: PH first (§1985:XIII.4.3.4 GR5b): U-PH PC 1 LC 0
      *>     (§1985:XIII.4.4.4 GR1). DE 1 is the first body group and
      *>     LC < FIRST DETAIL, so it goes on line 3 (§1985:XIII.3.10.8
      *>     GR4b). LC 3.
      *>   GENERATE 2, 3: 3 + 2 = 5, 5 + 2 = 7. LC 7.
      *>   GENERATE 4: U-DE 4; fit test 3b: 7 + 2 = 9 > LAST DETAIL 8,
      *>     so page advance processing: U-PF PC 1 LC 7 (PF on line 11
      *>     by §1985:XIII.3.15.4 GR3), page advance (LC to 0,
      *>     §1985:XIII.3.5.6 GR4; PAGE-COUNTER + 1,
      *>     §1985:XIII.3.5.5 GR5), U-PH PC 2 LC 0, then DE 4 is the
      *>     first body group of page 2: line 3. PC 2, LC 3.
      *> The PF USE line is shown only before TERMINATE, so the trace
      *> does not depend on what TERMINATE does with the last page.
      *> Fails if the page footing or heading run before the detail's
      *> USE procedure, if no page advance is taken, or if the detail
      *> is presented before the page heading.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F2906.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85f2906.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-V            PIC 9     VALUE 0.
       01  WS-SHOW         PIC X     VALUE "Y".
       01  WS-LC           PIC 99    VALUE 0.
       01  WS-PC           PIC 99    VALUE 0.
       01  WS-PC-E PIC Z9.
       01  WS-LC-E PIC Z9.
       01  WS-V-E PIC X.
       REPORT SECTION.
       RD  RPT PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 10.
       01  PH-G TYPE PH LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  DE-G TYPE DE LINE PLUS 2.
           02  COLUMN 1 PIC X(2) VALUE "DE".
           02  COLUMN 4 PIC 9 SOURCE WS-V.
       01  PF-G TYPE PF LINE 11.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-P.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "U-PH PC " WS-PC-E " LC " WS-LC-E.
       U-DE SECTION.
           USE BEFORE REPORTING DE-G.
       U-DE-P.
           MOVE WS-V TO WS-V-E
           DISPLAY "U-DE " WS-V-E.
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-P.
           IF WS-SHOW = "Y"
               MOVE PAGE-COUNTER TO WS-PC
               MOVE LINE-COUNTER TO WS-LC
               MOVE WS-PC TO WS-PC-E
               MOVE WS-LC TO WS-LC-E
               DISPLAY "U-PF PC " WS-PC-E " LC " WS-LC-E
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           MOVE 1 TO WS-V.
           GENERATE DE-G.
           MOVE 2 TO WS-V.
           GENERATE DE-G.
           MOVE 3 TO WS-V.
           GENERATE DE-G.
           MOVE 4 TO WS-V.
           GENERATE DE-G.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-PC TO WS-PC-E
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER PC " WS-PC-E " LC " WS-LC-E.
           MOVE "N" TO WS-SHOW.
           TERMINATE RPT.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM G85F2906.
      *>--- test
      *> id: 1985-GR-XIII_3_20_4-13
      *> rules: [1985-GR-XIII.3.20.4-13]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR13 (THE TYPE CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRIORV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-KEY PIC X VALUE "A".
       REPORT SECTION.
       RD  RPT
           CONTROLS ARE WS-KEY.
       01  DET-LINE TYPE IS DETAIL
               LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-KEY.
       01  CF-KEY TYPE IS CONTROL FOOTING WS-KEY
               LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X SOURCE WS-KEY.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CF-USE SECTION.
           USE BEFORE REPORTING CF-KEY.
       CF-PARA.
           DISPLAY "CF " WS-KEY.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET-LINE.
           MOVE "B" TO WS-KEY.
           GENERATE DET-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           EXIT PROGRAM.
       END PROGRAM PRIORV.
      *>--- test
      *> id: g85_bf35_04
      *> rules: [1985-GR-XIII.3.20.4-13]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR13 - prior values: a) a control footing's
      *> USE procedure and SOURCE clauses see the values that detected
      *> the break; b) at TERMINATE the control footings and the report
      *> footing see the prior values as though the highest control
      *> broke; c) every other reference (headings, details) sees the
      *> current values. Pinned by the CF lines at G2, G4, G5 (a: A+1,
      *> A+2, B+2, both in the USE DISPLAY and in the SOURCE columns of
      *> the file), by the T lines (b: C+5 while K1 K2 hold D+9) and by
      *> the CH and DE lines (c).
      *>
      *> SCENARIO. CONTROLS ARE FINAL K1 K2 (K1 PIC X major, K2 PIC S9
      *> SIGN LEADING SEPARATE minor). Every group is LINE PLUS 1 in an
      *> unpaged report (§1985:XIII.3.8.4 GR3) and has a USE BEFORE
      *> REPORTING procedure that DISPLAYs its tag and K1 K2
      *> (§1985:XIII.3.20.4 GR9 a, GR10 c, GR11 b: the USE procedure
      *> runs before the group is presented). Values per GENERATE: G1
      *> A+1, G2 A+2, G3 A+2, G4 B+2, G5 C+5; before TERMINATE D+9. The
      *> report file is read back and each line shown as R P<page>
      *> L<line> <text>; its COLUMN 5/6 SOURCE K1 K2 shows the values
      *> the SOURCE clauses saw.
      *>
      *> DERIVATION. G1, the chronologically first GENERATE: CH FINAL,
      *> CH K1, CH K2 major to minor, then the detail (§1985:XIII.4.3.4
      *> GR5), with the current values A+1, and the RWCS saves A,+1.
      *> G2: K2 changed, K1 did not, so the break is at the K2 level:
      *> CF K2 with the prior values A+1 (§1985:XIII.3.20.4 GR13a,
      *> then CH K2 and the detail with the current A+2 (GR13 c); K1's
      *> groups are not processed (§1985:XIII.4.3.4 GR6 a 2) and 3):
      *> only groups not more major than the highest break level); the
      *> saved set becomes A,+2. G3: no change, no break: the detail
      *> alone. G4: K1 changed (K2 did not): the break is associated
      *> with the HIGHEST level changed, K1, so CF K2 then CF K1 (minor
      *> to major) with the prior A+2, then CH K1, CH K2 (major to
      *> minor) with B+2. G5: both changed: the same shape at the K1
      *> level, prior B+2, current C+5. TERMINATE (values now D+9):
      *> every control footing, minor first, CF K2, CF K1, CF FINAL,
      *> then the report footing, all with the prior set C+5 as though
      *> a break in the most major control had been sensed
      *> (§1985:XIII.4.7.4 GR1, §1985:XIII.3.20.4 GR13b. The file
      *> holds the 22 lines in that order, LINE PLUS 1 each
      *> (§1985:XIII.3.10.8 GR4d.
      *>
      *> Fails if the hierarchy is misordered (a CF K1 at G2, CH groups
      *> minor first, CF groups major first), if a break is sensed at
      *> G3, if the prior values are not saved anew at each break (G4's
      *> CF would show A+1), if a control footing or the report footing
      *> sees current instead of prior values (D+9 at TERMINATE, B+2 at
      *> G4), or if a heading or detail sees prior values.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3504.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g85bf3504.txt".
           SELECT CHKR ASSIGN TO "g85bf3504.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHKR.
       01  CHKR-REC      PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-B            PIC X.
       01  WS-I            PIC 99    VALUE 0.
       01  WS-E            PIC 99    VALUE 0.
       01  WS-P            PIC 9     VALUE 1.
       01  WS-L            PIC 99    VALUE 1.
       01  WS-TAG          PIC X     VALUE SPACE.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  KEYS.
           05  K1          PIC X     VALUE "A".
           05  K2          PIC S9 SIGN LEADING SEPARATE VALUE +1.
       01  K2-E PIC +9.
       01  WS-P-E PIC X.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  R CONTROLS ARE FINAL K1 K2.
       01  CHF TYPE CONTROL HEADING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CHF".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CH1 TYPE CONTROL HEADING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CH1".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CH2 TYPE CONTROL HEADING K2 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CH2".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  DTL TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE ".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CF2 TYPE CONTROL FOOTING K2 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CF2".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CF1 TYPE CONTROL FOOTING K1 LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CF1".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  CFF TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "CFF".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       01  RFT TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF ".
           02  COLUMN 5 PIC X SOURCE K1.
           02  COLUMN 6 PIC 9 SOURCE K2.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-CHF SECTION.
           USE BEFORE REPORTING CHF.
       U-CHF-P.
           MOVE K2 TO K2-E
           DISPLAY "CHF " K1 K2-E.
       U-CH1 SECTION.
           USE BEFORE REPORTING CH1.
       U-CH1-P.
           MOVE K2 TO K2-E
           DISPLAY "CH1 " K1 K2-E.
       U-CH2 SECTION.
           USE BEFORE REPORTING CH2.
       U-CH2-P.
           MOVE K2 TO K2-E
           DISPLAY "CH2 " K1 K2-E.
       U-DTL SECTION.
           USE BEFORE REPORTING DTL.
       U-DTL-P.
           MOVE K2 TO K2-E
           DISPLAY "DE  " K1 K2-E.
       U-CF2 SECTION.
           USE BEFORE REPORTING CF2.
       U-CF2-P.
           MOVE K2 TO K2-E
           DISPLAY "CF2 " K1 K2-E.
       U-CF1 SECTION.
           USE BEFORE REPORTING CF1.
       U-CF1-P.
           MOVE K2 TO K2-E
           DISPLAY "CF1 " K1 K2-E.
       U-CFF SECTION.
           USE BEFORE REPORTING CFF.
       U-CFF-P.
           MOVE K2 TO K2-E
           DISPLAY "CFF " K1 K2-E.
       U-RFT SECTION.
           USE BEFORE REPORTING RFT.
       U-RFT-P.
           MOVE K2 TO K2-E
           DISPLAY "RF  " K1 K2-E.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R.
           DISPLAY "G1".
           GENERATE DTL.
           DISPLAY "G2".
           MOVE 2 TO K2.
           GENERATE DTL.
           DISPLAY "G3".
           GENERATE DTL.
           DISPLAY "G4".
           MOVE "B" TO K1.
           GENERATE DTL.
           DISPLAY "G5".
           MOVE "C" TO K1.
           MOVE 5 TO K2.
           GENERATE DTL.
           DISPLAY "T".
           MOVE "D" TO K1.
           MOVE 9 TO K2.
           TERMINATE R.
           CLOSE PRT.
           PERFORM READ-R.
           EXIT PROGRAM.
       READ-R.
           MOVE "R" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHKR.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHKR
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHKR-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHKR.
           PERFORM SHOW-LINE.
       RESET-RB.
           MOVE "N" TO WS-EOF.
           MOVE 1 TO WS-P.
           MOVE 1 TO WS-L.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
           MOVE SPACES TO WS-LINE.
       TAKE-BYTE.
           IF WS-B = SYM-LF
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF WS-B = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO WS-P
                   MOVE 1 TO WS-L
               ELSE
                   IF WS-B NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE (WS-I:1)
                       IF WS-B NOT = SPACE
                           MOVE WS-I TO WS-E
                       END-IF
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               MOVE WS-P TO WS-P-E
               MOVE WS-L TO WS-L-E
               DISPLAY WS-TAG " P" WS-P-E " L" WS-L-E " "
                   WS-LINE (1:WS-E)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
       END PROGRAM G85BF3504.
      *>--- test
      *> id: g85_bf35_05
      *> rules: [1985-GR-XIII.3.20.4-2, 1985-GR-XIII.3.20.4-3, 1985-GR-XIII.3.20.4-7]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR2 - the report heading is processed once
      *> per report, as its first group, during the chronologically
      *> first GENERATE; GR3 - the page heading is the first group of
      *> each page, except a) not on a page holding only a report
      *> heading or only a report footing, b) the second group after a
      *> report heading not on a page by itself; GR7 - the page footing
      *> is the last group of each page, except a) not on a page
      *> holding only a report heading or only a report footing, b)
      *> second to last before a report footing not on a page by
      *> itself.
      *>
      *> PAGE LIMIT 10 HEADING 1 FIRST DETAIL 3 LAST DETAIL 6 FOOTING
      *> 7. Each report file is read back as <report> P<page> L<line>
      *> <text> (a form feed starts a new page). R1: RH LINE 1, PH LINE
      *> PLUS 1, detail LINE PLUS 1, PF LINE 9, RF LINE PLUS 1; six
      *> GENERATEs. R2: RH LINE 1 NEXT GROUP NEXT PAGE, PH LINE 1, PF
      *> LINE 9, RF LINE 2 ON NEXT PAGE; one GENERATE.
      *>
      *> DERIVATION R1. "RH USE" is DISPLAYed between "AFTER INITIATE"
      *> and "AFTER GENERATE 1", once (GR2; its USE procedure runs as
      *> the group is processed, §1985:XIII.3.20.4 GR9a. Page 1: RH
      *> on line 1 (§1985:XIII.3.10.6 GR3a, final LINE-COUNTER 1 (GR5
      *> d); PH second, on 1 + 1 = line 2 (GR3 b; §1985:XIII.3.10.7 GR3
      *> b, folio XIII-31, kb/Work PB5789); details on
      *> lines 3 to 6 (the first on FIRST DETAIL, §1985:XIII.3.10.8 GR4
      *> b, then LINE-COUNTER + 1, GR4 d). The fifth detail's trial sum
      *> 7 exceeds LAST DETAIL 6, so a page advance (§1985:XIII.3.10.8
      *> GR3 b): PF last on page 1, line 9 (§1985:XIII.3.10.9 GR3a.
      *> Page 2: PH first, line 1 (no report heading on it: 1 + HEADING
      *> 1 - 1); details 5 and 6 on lines 3, 4; at TERMINATE PF on line
      *> 9 is second to last (GR7 b), and RF on 9 + 1 = line 10
      *> (§1985:XIII.3.10.10 GR3b.
      *>
      *> DERIVATION R2. Page 1 holds the report heading alone
      *> (§1985:XIII.3.10.6 GR4c: no PH (GR3 a) and no PF (GR7 a) on
      *> it. Page 2: PH line 1, the detail on FIRST DETAIL line 3, PF
      *> line 9. Page 3 holds the report footing alone on line 2
      *> (§1985:XIII.3.10.10 GR3c: no PH (GR3 a), no PF (GR7 a). PH
      *> and PF show PAGE-COUNTER (one per page advance).
      *>
      *> Fails if the report heading is processed at INITIATE or more
      *> than once, if a page heading or page footing appears on R2's
      *> page 1 or page 3, if R1's page heading precedes the report
      *> heading, or if R1's report footing precedes the last page
      *> footing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3505.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT1 ASSIGN TO "g85bf3505-1.txt".
           SELECT PRT2 ASSIGN TO "g85bf3505-2.txt".
           SELECT CHK1 ASSIGN TO "g85bf3505-1.txt".
           SELECT CHK2 ASSIGN TO "g85bf3505-2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT1 REPORT IS R1.
       FD  PRT2 REPORT IS R2.
       FD  CHK1.
       01  CHK1-REC      PIC X.
       FD  CHK2.
       01  CHK2-REC      PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF          PIC X     VALUE "N".
       01  WS-B            PIC X.
       01  WS-I            PIC 99    VALUE 0.
       01  WS-E            PIC 99    VALUE 0.
       01  WS-P            PIC 9     VALUE 1.
       01  WS-L            PIC 99    VALUE 1.
       01  WS-TAG          PIC X     VALUE SPACE.
       01  WS-LINE         PIC X(20) VALUE SPACES.
       01  WS-N            PIC 9     VALUE 0.
       01  WS-P-E PIC X.
       01  WS-L-E PIC Z9.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  RH1 TYPE REPORT HEADING LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  TYPE PAGE HEADING LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "PH ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  D-1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE ".
           02  COLUMN 4 PIC 9 SOURCE WS-N.
       01  TYPE PAGE FOOTING LINE 9.
           02  COLUMN 1 PIC X(3) VALUE "PF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  TYPE REPORT FOOTING LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       RD  R2 PAGE LIMIT 10 LINES HEADING 1
               FIRST DETAIL 3 LAST DETAIL 6 FOOTING 7.
       01  TYPE REPORT HEADING LINE 1 NEXT GROUP NEXT PAGE.
           02  COLUMN 1 PIC X(2) VALUE "RH".
       01  TYPE PAGE HEADING LINE 1.
           02  COLUMN 1 PIC X(3) VALUE "PH ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  D-2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE ".
           02  COLUMN 4 PIC 9 SOURCE WS-N.
       01  TYPE PAGE FOOTING LINE 9.
           02  COLUMN 1 PIC X(3) VALUE "PF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  TYPE REPORT FOOTING LINE 2 ON NEXT PAGE.
           02  COLUMN 1 PIC X(3) VALUE "RF ".
           02  COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH1 SECTION.
           USE BEFORE REPORTING RH1.
       U-RH1-P.
           DISPLAY "RH USE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT1 PRT2.
           INITIATE R1 R2.
           DISPLAY "AFTER INITIATE".
           MOVE 1 TO WS-N.
           GENERATE D-1.
           DISPLAY "AFTER GENERATE 1".
           PERFORM 5 TIMES
               ADD 1 TO WS-N
               GENERATE D-1
           END-PERFORM.
           MOVE 1 TO WS-N.
           GENERATE D-2.
           TERMINATE R1 R2.
           CLOSE PRT1 PRT2.
           PERFORM READ-1.
           PERFORM READ-2.
           EXIT PROGRAM.
       READ-1.
           MOVE "1" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHK1.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK1
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK1-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK1.
           PERFORM SHOW-LINE.
       READ-2.
           MOVE "2" TO WS-TAG.
           PERFORM RESET-RB.
           OPEN INPUT CHK2.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK2
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK2-REC TO WS-B
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK2.
           PERFORM SHOW-LINE.
       RESET-RB.
           MOVE "N" TO WS-EOF.
           MOVE 1 TO WS-P.
           MOVE 1 TO WS-L.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
           MOVE SPACES TO WS-LINE.
       TAKE-BYTE.
           IF WS-B = SYM-LF
               PERFORM SHOW-LINE
               ADD 1 TO WS-L
           ELSE
               IF WS-B = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO WS-P
                   MOVE 1 TO WS-L
               ELSE
                   IF WS-B NOT = SYM-CR
                       ADD 1 TO WS-I
                       MOVE WS-B TO WS-LINE (WS-I:1)
                       IF WS-B NOT = SPACE
                           MOVE WS-I TO WS-E
                       END-IF
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               MOVE WS-P TO WS-P-E
               MOVE WS-L TO WS-L-E
               DISPLAY WS-TAG " P" WS-P-E " L" WS-L-E " "
                   WS-LINE (1:WS-E)
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
           MOVE 0 TO WS-E.
       END PROGRAM G85BF3505.
      *>--- test
      *> id: g85_f01_02
      *> rules: [1985-GR-XIII.3.20.4-4, 1985-GR-XIII.3.20.4-6, 1985-GR-XIII.3.20.4-8]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.20.4 GR4 - CONTROL HEADING FINAL is processed during
      *> the first GENERATE (not at INITIATE); on a break the control
      *> headings of the break level and lower are processed: R1's CTL
      *> break processes CH CTL and then CH of the more minor CTLM, which
      *> never changes.
      *> §1985:XIII.3.20.4 GR6 - on a break the control footings of the
      *> break level or more minor are presented (CF CTLM, then CF CTL,
      *> on the CTL break); all control footings
      *> are presented at TERMINATE when a GENERATE was executed, CONTROL
      *> FOOTING FINAL once, as the last body group; none when no
      *> GENERATE was executed (report R2).
      *> §1985:XIII.3.20.4 GR8 - REPORT FOOTING is processed once, as the
      *> last group, during TERMINATE, and only if a GENERATE was executed
      *> for the report (R2 has none).
      *> No PAGE clause: each group is LINE PLUS 1 and ends on
      *> LINE-COUNTER + 1 (§1985:XIII.3.10.8 GR4 d, GR6 d). Each USE
      *> BEFORE REPORTING procedure runs just before its group is produced
      *> (§1985:XIII.4.9.4 GR4) and shows the LINE-COUNTER of its report.
      *> A compiler that processes CH FINAL at INITIATE, CF FINAL or RF
      *> before TERMINATE or twice, only the break level's CH or CF on a
      *> break, or any R2 group, fails a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0102.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "G85F0102.TXT".
           SELECT RPT2-FILE ASSIGN TO "G85F0102B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS R1.
       FD  RPT2-FILE
           REPORT IS R2.
       WORKING-STORAGE SECTION.
       01  WS-LC                   PIC 99.
       01  CTL                     PIC X VALUE "A".
       01  CTLM                    PIC X VALUE "1".
       01  CTL2                    PIC X VALUE "A".
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  R1
           CONTROLS ARE FINAL CTL CTLM.
       01  RH1 TYPE IS REPORT HEADING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RH".
       01  CHF TYPE IS CONTROL HEADING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(8) VALUE "CH FINAL".
       01  CHC TYPE IS CONTROL HEADING CTL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(6) VALUE "CH CTL".
           05  COLUMN NUMBER IS 8 PIC X SOURCE CTL.
       01  CHM TYPE IS CONTROL HEADING CTLM LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(6) VALUE "CH MIN".
       01  DE1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "DE".
           05  COLUMN NUMBER IS 4 PIC X SOURCE CTL.
       01  CFM TYPE IS CONTROL FOOTING CTLM LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(6) VALUE "CF MIN".
       01  CFC TYPE IS CONTROL FOOTING CTL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(6) VALUE "CF CTL".
       01  CFF TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(8) VALUE "CF FINAL".
       01  RF1 TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RF".
       RD  R2
           CONTROLS ARE FINAL CTL2.
       01  RH2 TYPE IS REPORT HEADING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RH".
       01  CHF2 TYPE IS CONTROL HEADING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(8) VALUE "CH FINAL".
       01  DE2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "DE".
       01  CFC2 TYPE IS CONTROL FOOTING CTL2 LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(6) VALUE "CF CTL".
       01  CFF2 TYPE IS CONTROL FOOTING FINAL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(8) VALUE "CF FINAL".
       01  RF2 TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(2) VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH1 SECTION.
           USE BEFORE REPORTING RH1.
       U-RH1-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 RH       " "LC " WS-LC-E.
       U-CHF SECTION.
           USE BEFORE REPORTING CHF.
       U-CHF-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CH FINAL " "LC " WS-LC-E.
       U-CHC SECTION.
           USE BEFORE REPORTING CHC.
       U-CHC-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CH CTL " CTL " LC " WS-LC-E.
       U-CHM SECTION.
           USE BEFORE REPORTING CHM.
       U-CHM-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CH MIN   " "LC " WS-LC-E.
       U-DE1 SECTION.
           USE BEFORE REPORTING DE1.
       U-DE1-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 DE " CTL " LC " WS-LC-E.
       U-CFM SECTION.
           USE BEFORE REPORTING CFM.
       U-CFM-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CF MIN   " "LC " WS-LC-E.
       U-CFC SECTION.
           USE BEFORE REPORTING CFC.
       U-CFC-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CF CTL   " "LC " WS-LC-E.
       U-CFF SECTION.
           USE BEFORE REPORTING CFF.
       U-CFF-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 CF FINAL " "LC " WS-LC-E.
       U-RF1 SECTION.
           USE BEFORE REPORTING RF1.
       U-RF1-P.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 RF       " "LC " WS-LC-E.
       U-RH2 SECTION.
           USE BEFORE REPORTING RH2.
       U-RH2-P.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 RH       " "LC " WS-LC-E.
       U-CHF2 SECTION.
           USE BEFORE REPORTING CHF2.
       U-CHF2-P.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 CH FINAL " "LC " WS-LC-E.
       U-DE2 SECTION.
           USE BEFORE REPORTING DE2.
       U-DE2-P.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 DE       " "LC " WS-LC-E.
       U-CFC2 SECTION.
           USE BEFORE REPORTING CFC2.
       U-CFC2-P.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 CF CTL   " "LC " WS-LC-E.
       U-CFF2 SECTION.
           USE BEFORE REPORTING CFF2.
       U-CFF2-P.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 CF FINAL " "LC " WS-LC-E.
       U-RF2 SECTION.
           USE BEFORE REPORTING RF2.
       U-RF2-P.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 RF       " "LC " WS-LC-E.
       END DECLARATIVES.
       MAIN-SECTION SECTION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE RPT2-FILE.
           INITIATE R1.
           DISPLAY "R1 INITIATED".
           GENERATE DE1.
           GENERATE DE1.
           MOVE "B" TO CTL.
           GENERATE DE1.
           DISPLAY "R1 BEFORE TERMINATE".
           TERMINATE R1.
           MOVE LINE-COUNTER OF R1 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R1 TERMINATED LC " WS-LC-E.
           INITIATE R2.
           TERMINATE R2.
           MOVE LINE-COUNTER OF R2 TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "R2 TERMINATED LC " WS-LC-E.
           CLOSE RPT-FILE RPT2-FILE.
           EXIT PROGRAM.
       END PROGRAM G85F0102.
