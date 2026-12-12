*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1270-page-footing-relative-past-page-limit
*> rules: [GR-13.18.39.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 a): "No report line will appear below this position on any page" (the page limit).
      *> cite.py: OK  13.18.39.4 2) a)  (General rules)
      *> A page footing of LINE PLUS 3 starts on FOOTING + integer-2 = 8 + 3 = 11 (13.18.35.4 GR5 b 4.), below the page limit 10; its
      *> lower limit is the page limit (13.18.57.4 GR8 g).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1270PAGEFOOTINGRELATIVEP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1270PAGEFOOTINGRELATIVEP.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE PF LINE PLUS 3.
           03  COLUMN 1 PIC X VALUE 'F'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-page-heading-relative-zero-above-heading
*> rules: [GR-13.18.39.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 c): "No report line will appear higher than this position on the page" (HEADING).
      *> cite.py: OK  13.18.39.4 2) c)  (General rules)
      *> A page heading of LINE PLUS 0, on every page with no report heading before it, starts on HEADING + integer-2 - 1 = 0
      *> (13.18.35.4 GR5 b 2.), above line 1; its upper limit is HEADING (13.18.57.4 GR7 b).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1270PAGEHEADINGRELATIVEZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1270PAGEHEADINGRELATIVEZ.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  G1 TYPE PH LINE PLUS 0.
           03  COLUMN 1 PIC X VALUE 'H'.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-report-heading-relative-zero-above-heading
*> rules: [GR-13.18.39.4-1]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 c): "No report line will appear higher than this position on the page" (HEADING).
      *> cite.py: OK  13.18.39.4 2) c)  (General rules)
      *> A report heading of LINE PLUS 0 starts on HEADING + integer-2 - 1 = 1 + 0 - 1 = 0 (13.18.35.4 GR5 b 1.), above line 1; its upper
      *> limit is HEADING (13.18.57.4 GR7 a).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1270REPORTHEADINGRELATIV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1270REPORTHEADINGRELATIV.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  G1 TYPE RH LINE PLUS 0.
           03  COLUMN 1 PIC X VALUE 'H'.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-page-heading-relative-past-first-detail
*> rules: [GR-13.18.39.4-1, GR-13.18.39.4-2, GR-13.18.57.4-8]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 d): "Any report heading (when not on a page by itself) or page heading shall be
      *> defined so that it terminates before this line [the FIRST DETAIL integer]."   cite.py: OK  13.18.39.4 2) d)  (General rules)
      *> A page heading of three relative lines starts on HEADING + integer-2 - 1, line 1 (13.18.35.4 GR5 b 2.) and ends on line 3,
      *> which is the FIRST DETAIL line itself; its lower limit is FIRST DETAIL - 1 = 2 (13.18.57.4 GR8 c). The three lines
      *> print on lines 1-3 and the first detail then overprints line 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGEHEADINGREL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGEHEADINGREL.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 3.
       01  PH1 TYPE PH.
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "H".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "H".
           03  LINE PLUS 1.
               05  COLUMN 1 PIC X VALUE "H".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-report-footing-relative-past-page-limit
*> rules: [GR-13.18.39.4-1, GR-13.18.39.4-4]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 a): "No report line will appear below this position on any page" (the page limit).
      *> cite.py: OK  13.18.39.4 2) a)  (General rules)
      *> A report footing of LINE PLUS 3 with no page footing before it starts on FOOTING + integer-2 = 8 + 3 = 11 (13.18.35.4 GR5 b 5.),
      *> below the page limit 10; its lower limit is the page limit (13.18.57.4 GR8 g).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1270REPORTFOOTINGRELATIV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1270REPORTFOOTINGRELATIV.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE RF LINE PLUS 3.
           03  COLUMN 1 PIC X VALUE 'F'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-page-footing-relative-zero-on-footing
*> rules: [GR-13.18.39.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 g): "Any page footing or report footing (when not on a page by itself) shall be defined
      *> so that it begins after this line" (the FOOTING integer).   cite.py: OK  13.18.39.4 2) g)  (General rules)
      *> A page footing of LINE PLUS 0 starts on FOOTING + integer-2 = 8 (13.18.35.4 GR5 b 4.), ON the FOOTING line, not after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1270PAGEFOOTINGRELATIVEZ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1270PAGEFOOTINGRELATIVEZ.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE PF LINE PLUS 0.
           03  COLUMN 1 PIC X VALUE 'F'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-report-footing-relative-zero-on-footing
*> rules: [GR-13.18.39.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.4 GR2 g): "Any page footing or report footing (when not on a page by itself) shall be defined
      *> so that it begins after this line" (the FOOTING integer).   cite.py: OK  13.18.39.4 2) g)  (General rules)
      *> A report footing of LINE PLUS 0 with no page footing starts on FOOTING + integer-2 = 8 (13.18.35.4 GR5 b 5.), ON the FOOTING
      *> line, not after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W12GPB1270REPORTFOOTINGRELATIV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W12GPB1270REPORTFOOTINGRELATIV.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WK PIC 9 VALUE 1.
       01  TB.
           05  TE PIC 9 OCCURS 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 10 LINES HEADING 1 FIRST DETAIL 4 FOOTING 8.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE 'A'.
       01  G1 TYPE RF LINE PLUS 0.
           03  COLUMN 1 PIC X VALUE 'F'.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-report-heading-above-heading
*> rules: [GR-13.18.39.4-2, GR-13.18.39.4-4, GR-13.18.57.4-7]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c) with 13.18.57.4 GR7 a): "The upper limit for a report heading or a page heading
      *> where no report heading appears on the same page is the line given by the HEADING integer."
      *> cite.py: OK  13.18.35.3 6) c) and 13.18.57.4 7)  (General rules)
      *> The HEADING integer is 2; RH LINE 1 lies above it (13.18.39.4 GR2 c: "No report line will appear higher than this position
      *> on the page").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270REPORTHEADINGA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270REPORTHEADINGA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2
           FIRST DETAIL 5 LAST DETAIL 10 FOOTING 12.
       01  RH1 TYPE RH LINE 1.
           03  COLUMN 1 PIC X VALUE "R".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-report-heading-after-page-heading
*> rules: [GR-13.18.39.4-4, GR-13.18.57.4-8]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c) with 13.18.57.4 GR8 b): "The lower limit for a report heading that does not appear
      *> on a page by itself is the line preceding the first line of the page heading."   cite.py: OK  13.18.35.3 6) c)  (Syntax
      *> rules)  and  13.18.57.4 8)  (General rules)
      *> The page heading starts on line 3, so a report heading that shares its page with it ends by line 2; RH LINE 4 lies below
      *> that lower limit. (The report heading has no NEXT GROUP NEXT PAGE, so it is not on a page by itself, GR8 a.)
      *> Refused from 2002 only: at 85 the limit is FIRST DETAIL minus 1 whatever the page heading (§1985:XIII.3.10.6 GR2a,
      *> kb/Work PB5981; XIII.3.8@1985-PAGE-CLAUSE/pb5981_report_heading_lower_limit_first_detail_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270REPORTHEADINGA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270REPORTHEADINGA.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES HEADING 2 FIRST DETAIL 8.
       01  RH1 TYPE RH LINE 4.
           03  COLUMN 1 PIC X VALUE "R".
       01  PH1 TYPE PH LINE 3.
           03  COLUMN 1 PIC X VALUE "H".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1059_page_last_control_heading
*> rules: [SR-13.18.39.3-1, SR-13.18.39.3-4, FMT-13.18.39.2]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059L.
      *> kb/Work PB1059 - ISO 13.18.39.2: the PAGE clause's fifth phrase
      *>   LAST {CONTROL HEADING | CH} IS integer-5
      *> (with FIRST DE / LAST DE as the 13.18.39.3 SR1 synonyms).
      *>   cite.py: OK  13.18.39.2  (General format)
      *> 13.18.39.4 GR2 e): "Integer-5 is the LAST CONTROL HEADING integer. It
      *> defines the last line position on which any line of a control heading
      *> may be printed."
      *>   cite.py: OK  13.18.39.4 2) e)  (General rules)
      *> 13.18.57.4 GR8 d): "The lower limit for a control heading is the line
      *> given by the LAST CONTROL HEADING integer."
      *>   cite.py: OK  13.18.57.4 8) d)  (General rules)
      *> 13.18.35.4 GR4 c): a body group whose first LINE clause is relative
      *> fits the page iff its trial sum does not exceed the group's lower
      *> limit; otherwise a page advance takes place before it is printed.
      *>   cite.py: OK  13.18.35.4 4)  (General rules)
      *> 13.18.39.4 GR3 c): if LAST CONTROL HEADING is omitted integer-5 is the
      *> LAST DETAIL integer, FOOTING, or the page limit - so WITHOUT the
      *> phrase the second control heading below would fit on page 1.
      *> DERIVATION: PAGE LIMIT IS 20 LINES, LAST CH IS 3 (HEADING and FIRST
      *> DETAIL default to 1, GR3 a)/b)). CONTROL IS CTL.
      *>   GENERATE with CTL "A": the first body group since INITIATE needs no
      *>   fit test; the control heading CH-A prints at lines 1 and 2 ("H=A",
      *>   "--") and the detail at line 3; LINE-COUNTER is 3.
      *>   GENERATE with CTL "B": control break. The control heading's lines
      *>   are both relative, trial sum >= 3 + 1 = 4 > the lower limit 3
      *>   (GR8 d)), so a page advance takes place and the heading prints at
      *>   lines 1 and 2 of page 2, the detail at line 3.
      *> The read-back numbers each physical line of a page; a form feed prints
      *> "(page)" and restarts the numbering.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB1059L.TXT".
           SELECT CHK ASSIGN TO "PB1059L.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-BYTE PIC X.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  CTL     PIC X     VALUE "A".
       REPORT SECTION.
       RD  R CONTROL IS CTL PAGE LIMIT IS 20 LINES
              LAST CH IS 3.
       01  CH-1 TYPE CONTROL HEADING CTL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC XX VALUE "H=".
               03  COLUMN 3 PIC X SOURCE CTL.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC XX VALUE "--".
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D1.
           MOVE "B" TO CTL.
           GENERATE D1.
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
                   DISPLAY "(page)"
                   MOVE 0 TO WS-LN
               WHEN WS-BYTE = X"0D"
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO WS-I
                   MOVE WS-BYTE TO WS-LINE(WS-I:1)
           END-EVALUATE.
       SHOW-LINE.
           ADD 1 TO WS-LN.
           DISPLAY "LINE " WS-LN " [" WS-LINE(1:4) "]".
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
END PROGRAM PB1059L.
*>--- test
*> id: pb1059-page-phrase-without-limit
*> rules: [SR-13.18.39.3-3, SR-13.18.39.3-4, FMT-13.18.39.2]
*> portable: unverified
*>---
      *> kb/Work PB1059 - ISO 13.18.39.3 SR3: "The HEADING, FIRST DETAIL, LAST
      *> CONTROL HEADING, LAST DETAIL, or FOOTING phrase may be specified only
      *> if integer-1 is specified."
      *>   cite.py: OK  13.18.39.3 3)  (Syntax rules)
      *> `PAGE 80 COLUMNS` is a legal PAGE clause (13.18.39.2: integer-2 alone
      *> is the second shape of the brace group, SR2), and `HEADING 2` is a
      *> legal phrase - but together they write a phrase with no integer-1,
      *> the page limit the phrase subdivides. The rule never had a screen
      *> while integer-1 was grammatically mandatory.
      *> No edition changes the rule (no introducedIn), so all four reject,
      *> with COBOL2709.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1059N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1059N1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
       RD  RP PAGE 80 COLUMNS HEADING 2.
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
*>--- test
*> id: pb1270-page-limit-over-9999
*> rules: [SR-13.18.39.3-5]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.3 SR5: "Integer-1 shall not exceed 9999."   cite.py: OK  13.18.39.3 5)  (Syntax rules)
      *> The page limit is 10000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGELIMITOVER9.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGELIMITOVER9.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10000 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
