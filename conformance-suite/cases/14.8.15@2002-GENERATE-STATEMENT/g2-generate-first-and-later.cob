      *>--- conformance-case
      *> id: g2-generate-first-and-later
      *> rules: [2002-GR-14.8.15.3-4, 2002-GR-14.8.15.3-5,
      *>    2002-SR-14.8.15.2-1, 2002-SR-14.8.15.2-2,
      *>    2002-FMT-14.8.15.1, 2014-GR-13.18.16.3-3,
      *>    2014-SR-14.9.15.2-1, 2014-SR-14.9.15.2-2,
      *>    2014-GR-14.9.15.3-4, 2014-GR-14.9.15.3-5,
      *>    2014-FMT-14.9.15.1, GR-14.9.16.4-5, 2002-GR-13.16.15.3-3,
      *>    GR-13.18.16.4-3, SR-14.9.16.3-1, GR-14.9.16.4-4]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.15.3 GR4 - the chronologically first GENERATE after
      *>   an INITIATE prints, in order: a) the report heading (and, if it
      *>   is on a page by itself, "an advance is made to the next
      *>   physical page, and PAGE-COUNTER is either incremented by 1 or,
      *>   if the report heading's NEXT GROUP clause has the WITH RESET
      *>   phrase, set to 1"); b) a page heading; c) "each control
      *>   heading is printed, wherever defined, in order from major to
      *>   minor"; d) "The specified detail is printed, unless summary
      *>   reporting is specified".
      *> §2002:14.8.15.3 GR5 - later GENERATEs: a) on a control break
      *>   "each control footing and control heading is printed, if
      *>   defined, up to the level of the control break"; b) the detail
      *>   unless summary reporting.
      *> §2002:14.8.15.2 SR1 - data-name-1 names a detail group and "may
      *>   be qualified by a report-name" (GENERATE DET OF R-G, accepted).
      *> §2002:14.8.15.2 SR2 - report-name-1 is used where the RD has a
      *>   CONTROL clause (GENERATE R-G, accepted; GR2: "no detail is
      *>   printed").
      *> DERIVATION. INITIATE: PAGE-COUNTER 1 (§2002:14.8.20.3 GR1c).
      *> R-G, CONTROLS FINAL WS-K (FINAL is the highest level,
      *>   §2002:13.16.15.3 GR2); RH LINE 1, PH LINE 2, so the RH is not
      *>   alone on its page.
      *>  GEN 1 (K=A N=1, the first): GR4 a-d: [RH] [PH 1] [CHF] [CHK A]
      *>   [DE A 1].
      *>  GEN 2 (DET OF R-G, no break): GR5 b: [DE A 2].
      *>  GEN 3 (K=B): break at WS-K (§2002:13.16.15.3 GR3: "control
      *>   break processing for that level and any lower levels"), FINAL
      *>   not broken. GR5 a: CF WS-K sees the prior value
      *>   (§2002:13.16.15.3 GR4a) [CFK A], then CH [CHK B]; GR5 b
      *>   [DE B 3].
      *>  GEN 4 (GENERATE R-G, K=C): GR5 a [CFK B] [CHK C]; GR2/GR5 b:
      *>   no detail, so no "DE C 4".
      *>  TERMINATE (§2002:14.8.42.3 GR3a-b): control items take prior
      *>   values, footings minor first as a most-major break: [CFK C]
      *>   [CFF]. No PF or RF is defined.
      *> R-P: RH NEXT GROUP NEXT PAGE - "the report heading is printed on
      *>   the first page of the report as the only report group on that
      *>   page" (§2002:13.16.35.3 GR3c); GR4 a: page advance and
      *>   PAGE-COUNTER incremented: [RH P] / page / [PH 2] [DE P].
      *> R-Q: the same WITH RESET - GR4 a and §2002:13.16.35.3 GR6:
      *>   PAGE-COUNTER set to 1: [RH Q] / page / [PH 1] [DE Q].
      *> Each heading and footing is shown by a USE BEFORE REPORTING
      *>   procedure for its group (a CF procedure sees the prior control
      *>   value, §2002:13.16.15.3 GR4a; a PH procedure shows
      *>   PAGE-COUNTER); the report files are not read back (their record
      *>   structure is the implementor's, §2002:13.3.4.3 GR4), and no
      *>   detail has a procedure, so whether a detail is printed is not
      *>   observed.
      *> EACH LEG CAN FAIL: CH printed minor first puts CHK A before CHF;
      *>   a CF that sees the new value shows CFK B for CFK A; an advance
      *>   that leaves PAGE-COUNTER alone shows PH 1 for R-P, and an
      *>   ignored RESET shows PH 2 for R-Q.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GEN01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRTG ASSIGN TO "G2GEN01G.TXT".
           SELECT PRTP ASSIGN TO "G2GEN01P.TXT".
           SELECT PRTQ ASSIGN TO "G2GEN01Q.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRTG REPORT IS R-G.
       FD  PRTP REPORT IS R-P.
       FD  PRTQ REPORT IS R-Q.
       WORKING-STORAGE SECTION.
       01  WS-K    PIC X     VALUE "A".
       01  WS-N    PIC 9     VALUE 0.
       01  WS-PC   PIC Z9.
       REPORT SECTION.
       RD  R-G CONTROLS ARE FINAL WS-K
           PAGE LIMIT 40 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 30 FOOTING 35.
       01  G-RH TYPE RH.
           02 LINE 1. 03 COLUMN 1 PIC X(2) VALUE "RH".
       01  G-PH TYPE PH.
           02 LINE 2. 03 COLUMN 1 PIC X(2) VALUE "PH".
                      03 COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  G-CHF TYPE CH FINAL.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(3) VALUE "CHF".
       01  G-CHK TYPE CH WS-K.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(3) VALUE "CHK".
                           03 COLUMN 5 PIC X SOURCE WS-K.
       01  DET TYPE DE.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(2) VALUE "DE".
                           03 COLUMN 4 PIC X SOURCE WS-K.
                           03 COLUMN 6 PIC 9 SOURCE WS-N.
       01  G-CFK TYPE CF WS-K.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(3) VALUE "CFK".
                           03 COLUMN 5 PIC X SOURCE WS-K.
       01  G-CFF TYPE CF FINAL.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(3) VALUE "CFF".
       RD  R-P
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01  P-RH TYPE RH NEXT GROUP NEXT PAGE.
           02 LINE 1. 03 COLUMN 1 PIC X(4) VALUE "RH P".
       01  P-PH TYPE PH.
           02 LINE 1. 03 COLUMN 1 PIC X(2) VALUE "PH".
                      03 COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  DET-P TYPE DE.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(4) VALUE "DE P".
       RD  R-Q
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15.
       01  Q-RH TYPE RH NEXT GROUP NEXT PAGE WITH RESET.
           02 LINE 1. 03 COLUMN 1 PIC X(4) VALUE "RH Q".
       01  Q-PH TYPE PH.
           02 LINE 1. 03 COLUMN 1 PIC X(2) VALUE "PH".
                      03 COLUMN 4 PIC 9 SOURCE PAGE-COUNTER.
       01  DET-Q TYPE DE.
           02 LINE PLUS 1. 03 COLUMN 1 PIC X(4) VALUE "DE Q".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-G-RH SECTION.
           USE BEFORE REPORTING G-RH.
       D-G-RH-P.
           DISPLAY "RH".
       D-G-PH SECTION.
           USE BEFORE REPORTING G-PH.
       D-G-PH-P.
           MOVE PAGE-COUNTER OF R-G TO WS-PC
           DISPLAY "PH" WS-PC.
       D-G-CHF SECTION.
           USE BEFORE REPORTING G-CHF.
       D-G-CHF-P.
           DISPLAY "CHF".
       D-G-CHK SECTION.
           USE BEFORE REPORTING G-CHK.
       D-G-CHK-P.
           DISPLAY "CHK " WS-K.
       D-G-CFK SECTION.
           USE BEFORE REPORTING G-CFK.
       D-G-CFK-P.
           DISPLAY "CFK " WS-K.
       D-G-CFF SECTION.
           USE BEFORE REPORTING G-CFF.
       D-G-CFF-P.
           DISPLAY "CFF".
       D-P-RH SECTION.
           USE BEFORE REPORTING P-RH.
       D-P-RH-P.
           DISPLAY "RH P".
       D-P-PH SECTION.
           USE BEFORE REPORTING P-PH.
       D-P-PH-P.
           MOVE PAGE-COUNTER OF R-P TO WS-PC
           DISPLAY "PH" WS-PC.
       D-Q-RH SECTION.
           USE BEFORE REPORTING Q-RH.
       D-Q-RH-P.
           DISPLAY "RH Q".
       D-Q-PH SECTION.
           USE BEFORE REPORTING Q-PH.
       D-Q-PH-P.
           MOVE PAGE-COUNTER OF R-Q TO WS-PC
           DISPLAY "PH" WS-PC.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN.
           OPEN OUTPUT PRTG.
           INITIATE R-G.
           MOVE "A" TO WS-K. MOVE 1 TO WS-N.
           GENERATE DET.
           MOVE 2 TO WS-N.
           GENERATE DET OF R-G.
           MOVE "B" TO WS-K. MOVE 3 TO WS-N.
           GENERATE DET.
           MOVE "C" TO WS-K. MOVE 4 TO WS-N.
           GENERATE R-G.
           TERMINATE R-G.
           CLOSE PRTG.
           DISPLAY "== R-P ==".
           OPEN OUTPUT PRTP.
           INITIATE R-P.
           GENERATE DET-P.
           TERMINATE R-P.
           CLOSE PRTP.
           DISPLAY "== R-Q ==".
           OPEN OUTPUT PRTQ.
           INITIATE R-Q.
           GENERATE DET-Q.
           TERMINATE R-Q.
           CLOSE PRTQ.
           STOP RUN.
