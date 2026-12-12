*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb6488-s1-page-limit-over-9999-2002
*> rules: [SR-13.18.39.3-5]
*> portable: unverified
*>---
*> A PAGE LIMIT OVER 9999 CITES THE RULE OF THE EDITION COMPILED AT (kb/Work PB6488). §2002:13.16.37.2 SR5: "Integer-1 shall not exceed 9999."
*> The page limit is 10000; the message names this edition's own clause, never the 2023 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1PAGELIMITOVER92002.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "P6488S1PAGELIMITOVER92002.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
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
*>--- test
*> id: pb6488-s1-page-limit-over-9999-2014
*> rules: [SR-13.18.39.3-5]
*> portable: unverified
*>---
*> A PAGE LIMIT OVER 9999 CITES THE RULE OF THE EDITION COMPILED AT (kb/Work PB6488). §2014:13.18.39.2 SR5: "Integer-1 shall not exceed 9999."
*> The page limit is 10000; the message names this edition's own clause, never the 2023 one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S1PAGELIMITOVER92014.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "P6488S1PAGELIMITOVER92014.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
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
*>--- test
*> id: pb1270-page-footing-over-limit
*> rules: [SR-13.18.39.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.3 SR6, the page limit (integer-1) is the last of the ascending integers.
      *> cite.py: OK  13.18.39.3 6)  (Syntax rules)
      *> The FOOTING integer 12 is greater than the page limit 10. The runtime ran from an inverted page model.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGEFOOTINGOVE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGEFOOTINGOVE.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES FOOTING 12.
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
*> id: pb1270-page-last-detail-after-footing
*> rules: [SR-13.18.39.3-6]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.3 SR6: the integers "shall be in ascending order, with equality allowed", and the
      *> order is HEADING, FIRST DETAIL, LAST CONTROL HEADING, LAST DETAIL, FOOTING, then the page limit (integer-3 through
      *> integer-7, then integer-1).   cite.py: OK  13.18.39.3 6)  (Syntax rules)
      *> LAST DETAIL 9 is greater than FOOTING 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGELASTDETAIL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGELASTDETAIL.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES LAST DETAIL 9 FOOTING 7.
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
*> id: pb1270-page-heading-after-first-detail
*> rules: [SR-13.18.39.3-6, GR-13.18.39.4-2]
*> portable: unverified
*>---
      *> kb/Work PB1270 - ISO 13.18.39.3 SR6: "Integer-3, integer-4, integer-5, integer-6, integer-7, and integer-1 shall be
      *> greater than zero. Wherever specified, they shall be in ascending order, with equality allowed."
      *> cite.py: OK  13.18.39.3 6)  (Syntax rules)
      *> The HEADING integer 5 is greater than the FIRST DETAIL integer 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1270PAGEHEADINGAFT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1270PAGEHEADINGAFT.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 10 LINES HEADING 5 FIRST DETAIL 3.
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
