      *>--- conformance-case
      *> id: pb7008_page_heading_below_report_heading_85
      *> rules: [1985-GR-XIII.3.10.7-1]
      *> flag: {kind: syntax, at: [85], why: "the LINE NUMBER and NEXT
      *>    GROUP clauses that disagree are in the source"}
      *> control: pb7008_page_heading_after_report_heading_85
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7008. As pb7008_page_heading_after_report_heading_85
      *>   but the page heading is at LINE 3, the report heading's
      *>   final LINE-COUNTER setting. §1985:XIII.3.10.7 GR1 (cite.py
      *>   OK): its first line is "one greater than the final
      *>   LINE-COUNTER setting established by the report heading",
      *>   4, and §1985:XIII.3.15.3 SR1 forbids a line outside the
      *>   vertical subdivision. Fails if the last printed line of the
      *>   report heading, 2, is taken for that setting.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7008HN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO P7008HNX.
       DATA DIVISION.
       FILE SECTION.
       FD PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD R1 PAGE LIMIT IS 12 LINES HEADING 2 FIRST DETAIL 5
           LAST DETAIL 9 FOOTING 9.
       01 RHG TYPE RH LINE 2 NEXT GROUP PLUS 1.
          02 COLUMN 1 PIC X(3) VALUE "RHA".
<<     01 PHG TYPE PH LINE 3.
          02 COLUMN 1 PIC X(3) VALUE "PHA".
       01 D1 TYPE DE LINE PLUS 1.
          02 COLUMN 9 PIC X(2) VALUE "DE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       PH-USE SECTION.
           USE BEFORE REPORTING PHG.
       PH-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE PH " WS-LC-E.
       DE-USE SECTION.
           USE BEFORE REPORTING D1.
       DE-USE-P.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "BEFORE DE " WS-LC-E.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "AFTER TERMINATE " WS-LC-E.
           CLOSE PF1.
           STOP RUN.
