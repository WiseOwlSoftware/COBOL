*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1222-relative-lines-largest-past-lower-limit
*> rules: [SR-13.18.35.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.35.3 SR6 d): the relative lines at the end of a group that holds an unconditional absolute
      *> line "shall not cause the report group's lower limit to be exceeded unless each of them is subject to a different PRESENT
      *> WHEN clause, in which case this rule applies only to the vertically largest of them."
      *> cite.py: OK  13.18.35.3 6) d)  (Syntax rules)
      *> LAST DETAIL is 10 (13.18.57.4 GR8 e). The tail lines carry different clauses, so only the largest is judged: LINE PLUS 2
      *> after LINE 9, alone, is line 11, past the lower limit.
      *> (PRESENT WHEN is a COBOL 2002 clause, so the program is refused for this rule at 2002 and later.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222RELATIVELINESL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222RELATIVELINESL.rpt".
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
       01  D1 TYPE DE.
           03  LINE 9.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 1 PRESENT WHEN WS-ON = 1.
               05  COLUMN 1 PIC X VALUE "B".
           03  LINE PLUS 2 PRESENT WHEN WS-ON = 2.
               05  COLUMN 1 PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1222-relative-tail-past-lower-limit
*> rules: [SR-13.18.35.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1222 - ISO 13.18.35.3 SR6 d): "If the report group consists of one or more absolute lines, not subject to any
      *> PRESENT WHEN clause, and ends in a set of relative lines, or groups of relative lines, they shall not cause the report
      *> group's lower limit to be exceeded unless each of them is subject to a different PRESENT WHEN clause".
      *> cite.py: OK  13.18.35.3 6) d)  (Syntax rules)
      *> LAST DETAIL is 10 (13.18.57.4 GR8 e). LINE 9 is unconditional and absolute; LINE PLUS 2 follows it to line 11, past the
      *> lower limit, and is subject to no PRESENT WHEN clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222RELATIVETAILPA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222RELATIVETAILPA.rpt".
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
       01  D1 TYPE DE.
           03  LINE 9.
               05  COLUMN 1 PIC X VALUE "A".
           03  LINE PLUS 2.
               05  COLUMN 1 PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           STOP RUN.
*>--- test
*> id: pb1270-page-heading-below-first-detail
*> rules: [SR-13.18.35.3-6, GR-13.18.39.4-1, GR-13.18.57.4-8]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c): "Any absolute report lines shall be defined in such a way that no line appears
      *> above the upper limit or below the lower limit allowed for the report group."   cite.py: OK  13.18.35.3 6) c)
      *> 13.18.57.4 GR8 c): "The lower limit for a page heading is the line number obtained by subtracting 1 from the FIRST DETAIL
      *> integer."   cite.py: OK  13.18.57.4 8) c)  (General rules)
      *> FIRST DETAIL is 5, so the page heading's lower limit is 4; PH LINE 7 lies below it. (13.18.39.4 GR2 d: a page heading
      *> "shall be defined so that it terminates before this line".)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGEHEADINGBEL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGEHEADINGBEL.rpt".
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
       01  PH1 TYPE PH LINE 7.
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
*> id: pb1270-detail-above-first-detail
*> rules: [SR-13.18.35.3-6, GR-13.18.57.4-7]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c) with 13.18.57.4 GR7 c): "The upper limit for a body group, if there is no control
      *> heading defined in the report with the OR PAGE phrase, is the line given by the FIRST DETAIL integer."
      *> cite.py: OK  13.18.35.3 6) c) and 13.18.57.4 7)  (General rules)
      *> FIRST DETAIL is 5; DE LINE 3 lies above it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270DETAILABOVEFIR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270DETAILABOVEFIR.rpt".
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
       01  D1 TYPE DE LINE 3.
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
*> id: pb1270-detail-below-last-detail
*> rules: [SR-13.18.35.3-6, GR-13.18.57.4-8]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.35.3 SR6 c) with 13.18.57.4 GR8 e): "The lower limit for a detail is the line given by the
      *> LAST DETAIL integer."   cite.py: OK  13.18.35.3 6) c) and 13.18.57.4 8) e)  (General rules)
      *> LAST DETAIL is 10; DE LINE 11 lies below it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270DETAILBELOWLAS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270DETAILBELOWLAS.rpt".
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
       01  D1 TYPE DE LINE 11.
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
*> id: pb1001-next-page-not-first-line
*> rules: [SR-13.18.35.3-7]
*> portable: unverified
*>---
*> A NEXT PAGE PHRASE ON A LATER LINE CLAUSE OF THE GROUP (kb/Work PB1001). ISO/IEC 1989:2023 §2023:13.18.35.3
*> SR7: "Within a given report group description, a NEXT PAGE phrase, if present, shall be specified only in
*> the first LINE clause." The phrase acts before any line is printed (§2023:13.18.35.4 GR4a: the page fit is
*> declared unsuccessful), so on a second line it would split the group across two pages, which GR2 forbids.
*> A rule of every edition: `LINE integer-1 ON NEXT PAGE` is COBOL-85 syntax.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1001NF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1001-next-page-not-first-line.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  DE-1 TYPE DETAIL.
           05  LINE 2.
               10  COLUMN 1 PIC X(5) VALUE "FIRST".
           05  LINE 4 ON NEXT PAGE.
               10  COLUMN 1 PIC X(6) VALUE "SECOND".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1001-next-page-in-page-heading
*> rules: [SR-13.18.35.3-8]
*> portable: unverified
*>---
*> A NEXT PAGE PHRASE IN A PAGE HEADING (kb/Work PB1001). ISO/IEC 1989:2023 §2023:13.18.35.3 SR8: "The NEXT PAGE
*> phrase may appear only in the description of a body group or a report footing." A page heading is printed
*> BY a page advance (§2023:13.18.57.4 GR6b), so it cannot ask for one. A rule of every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1001PH.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb1001-next-page-in-page-heading.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  PH-1 TYPE PAGE HEADING LINE 1 ON NEXT PAGE.
           05  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb6488-s1-next-page-in-page-heading-2002
*> rules: [SR-13.18.35.3-8]
*> portable: unverified
*>---
*> A NEXT PAGE PHRASE IN A PAGE HEADING CITES THE RULE OF THE EDITION COMPILED AT (kb/Work PB6488). §2002:13.16.33.2 SR8: "The NEXT PAGE phrase may appear only in the description of a body group or a report footing."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1NEXTPAGEINPAGE2002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P6488S1NEXTPAGEINPAGE2002.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  PH-1 TYPE PAGE HEADING LINE 1 ON NEXT PAGE.
           05  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb6488-s1-next-page-in-page-heading-2014
*> rules: [SR-13.18.35.3-8]
*> portable: unverified
*>---
*> A NEXT PAGE PHRASE IN A PAGE HEADING CITES THE RULE OF THE EDITION COMPILED AT (kb/Work PB6488). §2014:13.18.35.2 SR8: "The NEXT PAGE phrase may appear only in the description of a body group or a report footing."
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1NEXTPAGEINPAGE2014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P6488S1NEXTPAGEINPAGE2014.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT 20 LINES.
       01  PH-1 TYPE PAGE HEADING LINE 1 ON NEXT PAGE.
           05  COLUMN 1 PIC X(4) VALUE "HEAD".
       01  DE-1 TYPE DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
*>--- test
*> id: pb1248-or-page-heading-absolute-line
*> rules: [SR-13.18.35.3-9]
*> portable: unverified
*>---
      *> kb/Work PB1248 - ISO 13.18.35.3 SR9: "If the current report group is a
      *> control heading with the OR PAGE phrase, all the LINE clauses in the
      *> report group description shall be relative."
      *>   cite.py: OK  13.18.35.3 9)  (Syntax rules)
      *> `TYPE CH CX OR PAGE` (13.18.57.2) is legal, and `LINE 5` is legal in a
      *> control heading without the phrase - together they break SR9. The rule
      *> had no site while the phrase had no grammar surface.
      *> No edition changes the rule, so all four reject, with COBOL2199 (the
      *> LINE clause's syntax-rule band).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1248N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "PB1248N1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       WORKING-STORAGE SECTION.
       01  CX PIC X VALUE "A".
       REPORT SECTION.
       RD  RP CONTROL IS CX PAGE LIMIT IS 20 LINES.
       01  CH1 TYPE CH CX OR PAGE LINE 5.
           03  COLUMN 1 PIC X(3) VALUE "HHH".
       01  DL TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(2) VALUE "AB".
       PROCEDURE DIVISION.
           STOP RUN.
