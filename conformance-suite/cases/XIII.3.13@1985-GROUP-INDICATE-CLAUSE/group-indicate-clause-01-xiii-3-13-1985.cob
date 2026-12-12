      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g85_f30_02
      *> rules: [1985-FMT-XIII.3.13.2, 1985-GR-XIII.3.13.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.13.2 - the format GROUP INDICATE, only GROUP
      *> underlined (rendered page 624), so INDICATE is optional;
      *> §1985:XIII.3.13.4 GR1 - the item is presented only on the first
      *> presentation in the report and after every control break.
      * Both spellings of the format are written in one detail group:
      * COLUMN 1 SOURCE K1 GROUP INDICATE and COLUMN 4 VALUE "HDR"
      * GROUP.
      * COLUMN 8 SOURCE V carries no clause.  RD CONTROL IS K1, no PAGE.
      * DERIVATION (GR1): GENERATE 1 (K1=AA,V=1) is the first
      * presentation in the report (a) => [AA HDR 1]; GENERATE 2 (V=2)
      * follows no break, so both indicated items are spaces
      * => [       2]; GENERATE 3 (K1=BB,V=3) follows a control break
      * (c) => [BB HDR 3]; GENERATE 4 (V=4) => [       4].
      * A leg fails if either spelling is refused (the format grants
      * both) or if the indicated items are presented on the wrong
      * detail.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F3002.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "G85F3002.RPT".
           SELECT CHK ASSIGN TO "G85F3002.RPT".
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
       01  K1      PIC XX    VALUE "AA".
       01  V       PIC 9     VALUE 1.
       REPORT SECTION.
       RD  R1 CONTROL IS K1.
       01  DE1 TYPE DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC XX   SOURCE K1 GROUP INDICATE.
           05  COLUMN 4 PIC X(3) VALUE "HDR" GROUP.
           05  COLUMN 8 PIC 9    SOURCE V.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE1.
           MOVE 2 TO V.
           GENERATE DE1.
           MOVE "BB" TO K1.
           MOVE 3 TO V.
           GENERATE DE1.
           MOVE 4 TO V.
           GENERATE DE1.
           TERMINATE R1.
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
               DISPLAY "[" WS-LINE(1:8) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM G85F3002.
      *>--- test
      *> id: 1985-GR-XIII_3_13_4-1
      *> rules: [1985-GR-XIII.3.13.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.13.4 GR1 (THE GROUP INDICATE CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTFILE.
           SELECT IN-FILE ASSIGN TO RPTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K PIC X VALUE "A".
       01  WS-N PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-LEN PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-K
           PAGE LIMIT IS 3 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XX VALUE "AA" GROUP INDICATE.
           05  COLUMN NUMBER IS 4 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-N.
           GENERATE DL.
           MOVE 2 TO WS-N.
           GENERATE DL.
           MOVE "B" TO WS-K.
           MOVE 3 TO WS-N.
           GENERATE DL.
           MOVE 4 TO WS-N.
           GENERATE DL.
           MOVE 5 TO WS-N.
           GENERATE DL.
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
       END PROGRAM GRPIND.
      *>--- test
      *> id: pb5246_group_indicate_suppressed_generate_85
      *> rules: [1985-GR-XIII.3.13.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5246 - GROUP INDICATE after a GENERATE that SUPPRESS PRINTING kept from printing. Two editions, two rules:
      *>   §2023:13.18.28.4 GR1 (cite.py: OK; the 2002 text, 13.16.26.3 GR1, the same): GROUP INDICATE "has the same effect as a PRESENT WHEN
      *>   clause where the associated condition is true only on the first occasion that a GENERATE is issued for the current detail group
      *>   after" an INITIATE, a page advance or a control break. A GENERATE whose group the USE procedure suppressed WAS issued, so it
      *>   uses the occasion up.  §1985:XIII.3.13.4 GR1 (cite.py: OK): GROUP INDICATE "causes the SOURCE or VALUE clause to be ignored and
      *>   spaces supplied, except: a. On the first presentation of the detail report group in the report, ... c. On the first presentation
      *>   of the detail report group after every control break", and §1985:XIII.4.6.4 GR3 (cite.py: OK) says a SUPPRESS statement inhibits
      *>   "The presentation of the print lines of the report group": a suppressed GENERATE is no presentation, so the occasion is still owed.
      *> DERIVATION. WS-N 1 and 4 are suppressed. GENERATE 1 (suppressed), 2, 3; the control item WS-K changes to "B" (a control break:
      *> the indication is armed again); GENERATE 4 (suppressed), 5. The indicated items are the VALUE "AA" in columns 1-2 and WS-K in
      *> column 4; WS-N (column 6) prints always.
      *>   COBOL-85: the first presentation is GENERATE 2 ("AA A 2"), GENERATE 3 has spaces, the first one after the break is GENERATE 5.
      *>   COBOL-2002 and later: GENERATE 1 consumed the occasion, so 2 and 3 have spaces; GENERATE 4 consumed the one after the break, so
      *>   5 has spaces. Each leg can fail: an engine that applies either rule at the other edition changes the first and third lines.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5246H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB5246H.TXT".
           SELECT CHK ASSIGN TO "PB5246H.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC X     VALUE "A".
       01  WS-N    PIC 9     VALUE 0.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       REPORT SECTION.
       RD  RPT CONTROL IS WS-K PAGE LIMIT IS 20 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XX VALUE "AA" GROUP INDICATE.
           05  COLUMN NUMBER IS 4 PIC X SOURCE WS-K GROUP INDICATE.
           05  COLUMN NUMBER IS 6 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE BEFORE REPORTING DL.
       D1-P.
           IF WS-N = 1 OR WS-N = 4
               SUPPRESS PRINTING
           END-IF.
       END DECLARATIVES.
       M SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           MOVE 1 TO WS-N. GENERATE DL.
           MOVE 2 TO WS-N. GENERATE DL.
           MOVE 3 TO WS-N. GENERATE DL.
           MOVE "B" TO WS-K.
           MOVE 4 TO WS-N. GENERATE DL.
           MOVE 5 TO WS-N. GENERATE DL.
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
           PERFORM SHOW-LINE.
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
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:WS-I) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
       END PROGRAM PB5246H.
      *>--- test
      *> id: 1985-GR-XIII_3_13_4-2
      *> rules: [1985-GR-XIII.3.13.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.13.4 GR2 (THE GROUP INDICATE CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the witnesses-85m
      *> drafting pass (a first draft for a 1985 rule no pass had
      *> drafted, its expectation derived from the rule's text and its
      *> citations checked with cite.py) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIN2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISEOWL-PORTABLE
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "GRPIN2.RPT".
           SELECT IN-FILE ASSIGN TO "GRPIN2.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-LEN PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT.
       01  DL TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(3) VALUE "HDR" GROUP INDICATE.
           05  COLUMN 5 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-N.
           GENERATE DL.
           MOVE 2 TO WS-N.
           GENERATE DL.
           MOVE 3 TO WS-N.
           GENERATE DL.
           TERMINATE RPT.
           INITIATE RPT.
           MOVE 4 TO WS-N.
           GENERATE DL.
           MOVE 5 TO WS-N.
           GENERATE DL.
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
       END PROGRAM GRPIN2.
      *>--- test
      *> id: pb5806-group-indicate-no-column-85
      *> rules: [1985-SR-XIII.3.13.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB5806. §1985:XIII.3.13.3 SR1: "The GROUP INDICATE clause
      *> must only be specified in a detail report group entry that defines
      *> a printable item", and §1985:III.2 defines the printable item as an
      *> elementary report entry that "contains a COLUMN NUMBER clause, a
      *> PICTURE clause, and a SOURCE, SUM, or VALUE clause". The entry
      *> PIC ZZ9 SOURCE WB GROUP INDICATE has no COLUMN clause: refused at
      *> this edition as at the later ones. Table 1 (§1985:XIII.3.9.3 SR11)
      *> lists the combination as permissible, which is necessary and not
      *> sufficient: every syntax rule binds the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5806A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb5806a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "AAA".
       01 WB PIC 999 VALUE 7.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE IS DETAIL.
           03 LINE NUMBER IS PLUS 1.
               05 COLUMN NUMBER IS 2 PIC X(3) SOURCE WA.
               05 PIC ZZ9 SOURCE WB GROUP INDICATE.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPF.
           STOP RUN.
