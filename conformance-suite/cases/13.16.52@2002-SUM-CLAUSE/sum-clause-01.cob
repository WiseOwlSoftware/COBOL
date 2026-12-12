      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2sum02_sum_counter_digits_sign
      *> rules: [2002-GR-13.16.52.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.52.3 GR1 - each SUM entry has an independent sum
      *> counter and size error indicator; the counter's integral and
      *> fractional digits come from the entry's PICTURE "excluding
      *> insertion editing characters"; the counter "is signed, whether
      *> or not the corresponding PICTURE clause has an operational sign".
      *>
      *> DERIVATION (2002 text only).  Two GENERATE DET: WS-P = -3 then
      *> +5; WS-Q = 5, WS-R = 50, WS-F = 1.25 both times.  GR3: each
      *> addition follows ADD with ON SIZE ERROR (a size error leaves the
      *> counter unchanged and sets its indicator); GR4: a set indicator
      *> fills the printable item with spaces, otherwise the counter is
      *> MOVEd to it.
      *>  KA PIC 99 SUM WS-P: signed counter -3 + 5 = 2           => 02
      *>     (an unsigned counter would hold 3, then 8: 08)
      *>  KB, KC PIC 99 SUM WS-Q: two independent counters, 10 each
      *>                                                     => 10 10
      *>  KE PIC 9 SUM WS-Q: one digit; 5 + 5 = 10 is a size error, the
      *>     indicator of KE alone is set                    => (space)
      *>  KG PIC 99 SUM WS-Q: same addend, own indicator unset  => 10
      *>  KH PIC 9,9 SUM WS-R: two digits (the comma is insertion
      *>     editing); 50 + 50 = 100 is a size error         => 3 spaces
      *>  KI PIC 9,99 SUM WS-R: three digits                   => 1,00
      *>  KJ PIC 9.9 SUM WS-F: one fractional digit; each ADD truncates
      *>     (14.6.3): 1.25 -> 1.2, 1.2 + 1.25 = 2.45 -> 2.4     => 2.4
      *>     (a two-fraction-digit counter would hold 2.50: 2.5)
      *> cite.py --check: OK §2002:13.16.52.3 GR1, GR3, GR4; §2002:14.6.3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum02.txt".
           SELECT CHK ASSIGN TO "g2sum02.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-P    PIC S9    VALUE 0.
       01  WS-Q    PIC 9     VALUE 5.
       01  WS-R    PIC 99    VALUE 50.
       01  WS-F    PIC 9V99  VALUE 1.25.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DET TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "DET".
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           05  KA COLUMN 1  PIC 99   SUM WS-P.
           05  KB COLUMN 4  PIC 99   SUM WS-Q.
           05  KC COLUMN 7  PIC 99   SUM WS-Q.
           05  KE COLUMN 10 PIC 9    SUM WS-Q.
           05  KG COLUMN 12 PIC 99   SUM WS-Q.
           05  KH COLUMN 15 PIC 9,9  SUM WS-R.
           05  KI COLUMN 19 PIC 9,99 SUM WS-R.
           05  KJ COLUMN 24 PIC 9.9  SUM WS-F.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE -3 TO WS-P.
           GENERATE DET.
           MOVE 5 TO WS-P.
           GENERATE DET.
           TERMINATE R.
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
       END PROGRAM G2SUM02.
      *>--- test
      *> id: g2sum04_sum_absent_addend_present_when_odo
      *> rules: [2002-GR-13.16.52.3-11, 2002-GR-13.16.52.3-8]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.52.3 GR11 - "If the operand is data-name-1 and is
      *>   declared to be absent as a result of a PRESENT WHEN clause or
      *>   an OCCURS clause with the DEPENDING phrase, data-name-1 is not
      *>   added into the sum counter during the processing that
      *>   instance of the report group in which data-name-1 is defined."
      *>   BOTH branches: DP (PRESENT WHEN) and DX (OCCURS DEPENDING).
      *> §2002:13.16.52.3 GR8a - "each occurrence of the addend is added
      *>   into the corresponding occurrence of the sum counter" (DX and
      *>   TX are each subject to one level of repetition, SR3 c), d)).
      *> §2002:13.16.39.3 GR2b - "If condition-1 is false, the
      *>   corresponding data item is declared to be absent".
      *> §2002:13.16.36.3 GR13 - with data-name-1 in integer-1 to
      *>   (integer-2 - 1) "the OCCURS clause has the same effect as an
      *>   OCCURS clause with no TO or DEPENDING phrases and with an
      *>   integer-2 equal to the current value of data-name-1"; outside
      *>   that range, as though written without TO and DEPENDING.
      *> §2002:13.16.52.3 GR7a - "adding takes place when the report
      *>   group description containing data-name-1 is processed".
      *>
      *> DERIVATION. Three GENERATE DET, then TERMINATE (FINAL footing):
      *>  (AMT,N) = (2,3): N=3 is outside 1..2, so 3 occurrences; DP
      *>   absent (2 > 5 false). Line: DA 02, DX 02 02 02.
      *>  (7,1): DP present; one DX occurrence.  Line: 07 07 07
      *>  (4,2): DP absent; two DX occurrences.  Line: 04, DX 04 04
      *>  TA = 2+7+4 = 013 (no absence; the control leg).
      *>  TP = 7 = 007: GR11, DP not added when absent (13 if it were).
      *>  TX(1) = 2+7+4 = 013, TX(2) = 2+4 = 006, TX(3) = 2 = 002:
      *>   GR8 a) per occurrence, GR11 an absent occurrence adds nothing
      *>   (an implementation summing every declared occurrence answers
      *>   013 013 013).
      *>  Columns: DET DA 1, DP 4, DX 7 STEP 3; CF TA 1, TP 5, TX 9 STEP 4.
      *> cite.py --check: OK §2002:13.16.52.3 GR7, GR8, GR11;
      *>   §2002:13.16.52.2 SR3; §2002:13.16.39.3 GR2;
      *>   §2002:13.16.36.3 GR13.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum04.txt".
           SELECT CHK ASSIGN TO "g2sum04.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-AMT  PIC 99    VALUE 0.
       01  WS-N    PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  R CONTROLS ARE FINAL.
       01  DET TYPE DE LINE PLUS 1.
           05  DA COLUMN 1 PIC 99 SOURCE WS-AMT.
           05  DP COLUMN 4 PIC 99 SOURCE WS-AMT
                   PRESENT WHEN WS-AMT > 5.
           05  DX COLUMN 7 PIC 99 SOURCE WS-AMT
                   OCCURS 1 TO 3 DEPENDING ON WS-N STEP 3.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           05  TA COLUMN 1 PIC 999 SUM DA.
           05  TP COLUMN 5 PIC 999 SUM DP.
           05  TX COLUMN 9 PIC 999 SUM DX OCCURS 3 STEP 4.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 2 TO WS-AMT. MOVE 3 TO WS-N.
           GENERATE DET.
           MOVE 7 TO WS-AMT. MOVE 1 TO WS-N.
           GENERATE DET.
           MOVE 4 TO WS-AMT. MOVE 2 TO WS-N.
           GENERATE DET.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                       MOVE CHK-REC TO WS-BYTE
                       PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0
               PERFORM SHOW-LINE
           END-IF.
           GOBACK.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN WS-BYTE = X"0A"
                   PERFORM SHOW-LINE
               WHEN WS-BYTE = X"0C"
                   IF WS-I > 0
                       PERFORM SHOW-LINE
                   END-IF
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:20) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM G2SUM06.
      *>--- test
      *> id: g2sum01_sum_cd_addends_timing
      *> rules: [2002-GR-13.16.52.3-6, 2002-GR-13.16.52.3-7, 2002-GR-13.16.52.3-9]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.52.3 GR6, GR7, GR9 - SUM addends that are items of a
      *> record under a CD (SR4: identifier-1 "shall specify a numeric
      *> data item not defined in the report section"; SR5: an
      *> expression's identifiers "may reference entries in any section
      *> of the data division other than the report section"), and a
      *> rolled total over a SOURCE entry whose operand is a CD item.
      *> The communication facility is obsolete at 2002 (COBOL0903 is a
      *> warning and does not fail the case).
      *>
      *> DERIVATION (2002 text only).  WS-B = 1 throughout.  Three
      *> GENERATEs: DL with CD-N = 5, DL2 with CD-N = 7, DL with CD-N = 3.
      *> INITIATE zeroes every counter (GR2); CFT and RFT print once, at
      *> TERMINATE.
      *>  DL lines: DSRC SOURCE CD-N, DVAL VALUE 2   => 005 2, 003 2
      *>  TA SUM CD-N: GR7 c) 1 "whenever any GENERATE statement is
      *>     executed for the current report or any detail": 5+7+3 => 015
      *>  TB SUM CD-N UPON DL2: GR7 c) 2 "whenever any GENERATE statement
      *>     is executed for a detail referenced by the UPON phrase" => 007
      *>  TC SUM CD-N CD-N: GR7 "added into the sum counter as many times
      *>     as data-name-1 or identifier-1 is referenced": 2 x 15  => 030
      *>  TD SUM CD-N UPON DL2 DL2: GR7 "the adding takes place as many
      *>     times as data-name-2 appears in the UPON phrase": 2 x 7 => 014
      *>  TE SUM DSRC: GR7 a) adding "when the report group description
      *>     containing data-name-1 is processed" (DL only, not DL2);
      *>     GR6 "the value added is that of the operand of the SOURCE or
      *>     VALUE clause" (CD-N at that time): 5+3                 => 008
      *>  TF SUM DVAL: GR6, the VALUE operand 2, twice              => 004
      *>  TG SUM (CD-N + 1) CD-N WS-B: GR9 "the result is the same as when
      *>     all the addends were summed separately ... and the results
      *>     added together": (6+5+1) + (8+7+1) + (4+3+1)            => 036
      *>  TH SUM CD-N SUM WS-B UPON DL2: two SUM phrases, the UPON
      *>     belonging to the second only; GR9: 15 + 1                => 016
      *>  SZ (report footing) SUM TA: GR6 "the value added is that of the
      *>     corresponding sum counter", its own additions "completed
      *>     before"; GR7 a) added when CFT is processed, before GR2's
      *>     reset of TA at the end of CFT                            => 015
      *> Each leg fails on a counter that adds at the wrong GENERATE, adds
      *> a repeated operand or UPON detail once, takes a SOURCE entry's
      *> printed rather than operand value, or reads TA after its reset.
      *> cite.py --check: OK §2002:13.16.52.3 GR2, GR6, GR7, GR9;
      *>   §2002:13.16.52.2 SR4, SR5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum01.txt".
           SELECT CHK ASSIGN TO "g2sum01.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-B    PIC 9     VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-REC.
           02  CD-PAD PIC X(84).
           02  CD-N   PIC 9(3).
       REPORT SECTION.
       RD  R CONTROL IS FINAL.
       01  DL TYPE DETAIL LINE PLUS 1.
           05  DSRC COLUMN 1 PIC 999 SOURCE CD-N.
           05  DVAL COLUMN 5 PIC 9 VALUE 2.
       01  DL2 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "DL2".
       01  CFT TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               05  COLUMN 1  PIC X(2) VALUE "A=".
               05  TA COLUMN 3  PIC 999 SUM CD-N.
               05  COLUMN 7  PIC X(2) VALUE "B=".
               05  TB COLUMN 9  PIC 999 SUM CD-N UPON DL2.
               05  COLUMN 13 PIC X(2) VALUE "C=".
               05  TC COLUMN 15 PIC 999 SUM CD-N CD-N.
               05  COLUMN 19 PIC X(2) VALUE "D=".
               05  TD COLUMN 21 PIC 999 SUM CD-N UPON DL2 DL2.
           02  LINE PLUS 1.
               05  COLUMN 1  PIC X(2) VALUE "E=".
               05  TE COLUMN 3  PIC 999 SUM DSRC.
               05  COLUMN 7  PIC X(2) VALUE "F=".
               05  TF COLUMN 9  PIC 999 SUM DVAL.
               05  COLUMN 13 PIC X(2) VALUE "G=".
               05  TG COLUMN 15 PIC 999 SUM (CD-N + 1) CD-N WS-B.
               05  COLUMN 19 PIC X(2) VALUE "H=".
               05  TH COLUMN 21 PIC 999 SUM CD-N SUM WS-B UPON DL2.
       01  RFT TYPE REPORT FOOTING.
           02  LINE PLUS 1.
               05  COLUMN 1  PIC X(2) VALUE "Z=".
               05  SZ COLUMN 3  PIC 999 SUM TA.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 5 TO CD-N.
           GENERATE DL.
           MOVE 7 TO CD-N.
           GENERATE DL2.
           MOVE 3 TO CD-N.
           GENERATE DL.
           TERMINATE R.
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
       END PROGRAM G2SUM01.
      *>--- test
      *> id: g2sum07_sum_repository_intrinsic_unprefixed
      *> rules: [2002-SR-13.16.52.2-1, 2002-GR-12.2.7.3-13]
      *> accept: [2002]
      *>---
      *> A REPOSITORY-declared SUM intrinsic written without FUNCTION
      *> inside report clause operands (kb/Work PB5652).
      *> §2002:12.2.7.3 GR13 - "Within the scope of the containing
      *> environment division, intrinsic-function-name-1 may be specified
      *> in a function-identifier without being preceded by the word
      *> FUNCTION."  COBOL 2002 has no rule that makes a bare SUM in a
      *> report entry the SUM clause keyword (that is SR9 of the 2014
      *> SUM clause), so where the entry owes an operand SUM(...) is the
      *> function.
      *> §2002:13.16.52.2 SR1 - "Each data-name-1, identifier-1 or
      *> arithmetic-expression-1 is an addend.  The whole clause is
      *> referred to as a SUM clause even though the SUM keyword may
      *> appear more than once."
      *> DERIVATION.  WA = 1, WB = 10, WC = 100, so SUM(WB WC) = 110.
      *> One GENERATE DET, no UPON: each addend is added when the
      *> GENERATE executes (§2002:13.16.52.3 GR7c), then the line prints.
      *>  A  SUM OF WA + SUM(WB WC)        1 + 110       => 0111
      *>  B  SOURCE WA + SUM(WB WC)        1 + 110       => 0111
      *>  C  SOURCE SUM(1 2 3)             6             => 0006
      *>  D  SUM OF SUM(WB WC)             110           => 0110
      *>  E  SUM WA SUM (WB * WC)          a SUM written after a
      *>     complete addend begins a second SUM group (SR1's repeated
      *>     keyword), whose addend is (WB * WC):  1 + 1000  => 1001
      *>  F  PRESENT WHEN SUM(WB WC) = 110 true, present   => Y
      *>  G  PRESENT WHEN SUM(WB WC) > 110 false, absent   => space
      *>     (§2002:13.16.39.3 GR2b: as though the entry were omitted)
      *>  H  VALUE "Z"                                     => Z
      *>  I  SOURCE FUNCTION MAX(WA SUM(WB WC))  max(1,110) => 110
      *> A leg fails if the unprefixed SUM is read as the SUM clause
      *> (the entry does not compile), if E's second SUM is read as the
      *> function, or if a sum is formed wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       REPOSITORY.
           FUNCTION SUM INTRINSIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum07.txt".
           SELECT CHK ASSIGN TO "g2sum07.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WA      PIC 9(3)  VALUE 1.
       01  WB      PIC 9(3)  VALUE 10.
       01  WC      PIC 9(3)  VALUE 100.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(4) SUM OF WA + SUM(WB WC).
           03  COLUMN 6  PIC 9(4) SOURCE WA + SUM(WB WC).
           03  COLUMN 11 PIC 9(4) SOURCE SUM(1 2 3).
           03  COLUMN 16 PIC 9(4) SUM OF SUM(WB WC).
           03  COLUMN 21 PIC 9(4) SUM WA SUM (WB * WC).
           03  COLUMN 26 PIC X VALUE "Y"
                   PRESENT WHEN SUM(WB WC) = 110.
           03  COLUMN 28 PIC X VALUE "N"
                   PRESENT WHEN SUM(WB WC) > 110.
           03  COLUMN 30 PIC X VALUE "Z".
           03  COLUMN 32 PIC 9(3)
                   SOURCE FUNCTION MAX(WA SUM(WB WC)).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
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
       END PROGRAM G2SUM07.
      *>--- test
      *> id: g2sum03_sum_rolled_detail_page_footing
      *> rules: [2002-SR-13.16.52.2-3]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:13.16.52.2 SR3f - the two "may" grants no other 2002
      *> accepted case shows: "The current report group may be a detail
      *> and data-name-1 may be defined in a different detail" (T2 in D2
      *> sums X1 of D1) and "The current report group may be a page
      *> footing and data-name-1 may be defined in any body group" (TP in
      *> the page footing sums X1 of D1).
      *>
      *> DERIVATION (2002 text only).  GENERATE D1 with WS-A = 3, then 4,
      *> GENERATE D2, GENERATE D1 with WS-A = 5, TERMINATE.
      *>  D1 lines print X1                              => 03, 04, 05
      *>  §2002:13.16.52.3 GR7a: "adding takes place when the report
      *>  group description containing data-name-1 is processed", so
      *>  each GENERATE D1 adds X1 into both counters.
      *>  D2 (after two D1): T2 = 3 + 4                  => 007
      *>  Page footing: §2002:13.16.55.3 GR6f prints it "as the last
      *>  report group on each page", here at TERMINATE; TP = 3 + 4 + 5
      *>  (printing D2 resets T2 only, GR1 independent counters) => 012
      *> Blank lines of the page are not displayed.
      *> cite.py --check: OK §2002:13.16.52.2 SR3; §2002:13.16.52.3 GR7;
      *>   §2002:13.16.55.3 GR6; §2002:14.8.42.3 GR3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum03.txt".
           SELECT CHK ASSIGN TO "g2sum03.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-A    PIC 99    VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       REPORT SECTION.
       RD  R PAGE LIMIT 20 LINES FIRST DETAIL 2 LAST DETAIL 15
           FOOTING 18.
       01  D1 TYPE DE LINE PLUS 1.
           05  X1 COLUMN 1 PIC 99 SOURCE WS-A.
       01  D2 TYPE DE LINE PLUS 1.
           05  T2 COLUMN 1 PIC 999 SUM X1.
       01  PFG TYPE PF LINE 19.
           05  TP COLUMN 1 PIC 999 SUM X1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           MOVE 3 TO WS-A.
           GENERATE D1.
           MOVE 4 TO WS-A.
           GENERATE D1.
           GENERATE D2.
           MOVE 5 TO WS-A.
           GENERATE D1.
           TERMINATE R.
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
       END PROGRAM G2SUM03.
      *>--- test
      *> id: g2sum05_sum_cd_addend_not_numeric
      *> rules: [2002-SR-13.16.52.2-4]
      *> portable: unverified
      *>---
      *> §2002:13.16.52.2 SR4 - "If the addend is identifier-1, it shall
      *> specify a numeric data item not defined in the report section."
      *> CA is an alphabetic PIC A(3) item of a record under a CD
      *> (§2002:A.1.1.2): not defined in the report section, but not
      *> numeric, so SUM OF CA is refused (COBOL2045) at line 37.  The
      *> accepted numeric CD addend is g2sum04_sum_cd_identifier_expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SUM05.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "g2sum05.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CN   PIC 9(3).
           05 CA   PIC A(3).
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1  PIC 9(3) SOURCE IS CN.
       01  CFT TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           03  COLUMN 1  PIC 9(4) SUM OF CA.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DET.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
