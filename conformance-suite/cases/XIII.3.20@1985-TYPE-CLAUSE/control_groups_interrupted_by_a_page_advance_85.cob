      *>--- conformance-case
      *> id: control_groups_interrupted_by_a_page_advance_85
      *> rules: [1985-GR-XIII.3.20.4-12]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.4 GR12: "When the report writer control system
      *> is processing a control heading, control footing, or detail
      *> report group" it "may have to interrupt the processing of that
      *> body group after determining that the body group is to be
      *> presented, and execute a page advance (and process page
      *> footing and page heading report groups) before actually
      *> presenting the body group." The control headings and the
      *> details end by line 8, the control footings by line 10. The
      *> control heading takes LINE PLUS 2, the control footing LINE
      *> PLUS 3, the detail LINE PLUS 1. Page 1: control heading of A
      *> on line 3, details on 4 to 8. Break to B, FOOTING: 8 + 3 = 11
      *> is greater than 10, so the procedure of the footing runs, then
      *> the page footing (page 1, line 8) and the page heading (page
      *> 2), and the footing is on line 3. The control heading of B is
      *> on line 5 and the detail on line 6. One more detail: line 7.
      *> Break to C, HEADING: the footing of B is on line 7 + 3 = 10.
      *> For the heading 10 + 2 = 12 is greater than 8, so its
      *> procedure runs, then the page footing (page 2, line 10) and
      *> the page heading (page 3); the heading is on line 3 and the
      *> detail on line 4. The groups of TERMINATE are not shown. In
      *> the procedure of a control footing the control item has its
      *> new value, so the procedures of the footings show no value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CGPGADV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "cgpgadv.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  CK      PIC X     VALUE "A".
       01  WS-SHOW PIC X     VALUE "Y".
       01  PC-E    PIC Z9.
       01  LC-E    PIC Z9.
       REPORT SECTION.
       RD  RPT CONTROL IS CK
           PAGE LIMIT IS 12 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 8 FOOTING 10.
       01  PH-G TYPE PH LINE 1.
           02  COLUMN 1 PIC X(2) VALUE "PH".
       01  CH-G TYPE CH CK LINE PLUS 2.
           02  COLUMN 1 PIC X(2) VALUE "CH".
       01  DE-G TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DE".
       01  CF-G TYPE CF CK LINE PLUS 3.
           02  COLUMN 1 PIC X(2) VALUE "CF".
       01  PF-G TYPE PF LINE 11.
           02  COLUMN 1 PIC X(2) VALUE "PF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-P.
           MOVE PAGE-COUNTER TO PC-E.
           DISPLAY "PAGE HEADING, PAGE " PC-E.
       U-CH SECTION.
           USE BEFORE REPORTING CH-G.
       U-CH-P.
           DISPLAY "CONTROL HEADING " CK.
       U-CF SECTION.
           USE BEFORE REPORTING CF-G.
       U-CF-P.
           IF WS-SHOW = "Y"
               DISPLAY "CONTROL FOOTING"
           END-IF.
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-P.
           IF WS-SHOW = "Y"
               MOVE PAGE-COUNTER TO PC-E
               MOVE LINE-COUNTER TO LC-E
               DISPLAY "PAGE FOOTING, PAGE " PC-E " LINE " LC-E
           END-IF.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE RPT.
           PERFORM GEN-P 5 TIMES.
           PERFORM SHOW-P.
           MOVE "B" TO CK.
           PERFORM GEN-P.
           PERFORM SHOW-P.
           PERFORM GEN-P.
           MOVE "C" TO CK.
           PERFORM GEN-P.
           PERFORM SHOW-P.
           MOVE "N" TO WS-SHOW.
           TERMINATE RPT.
           CLOSE PRT.
           STOP RUN.
       GEN-P.
           GENERATE DE-G.
       SHOW-P.
           MOVE PAGE-COUNTER TO PC-E.
           MOVE LINE-COUNTER TO LC-E.
           DISPLAY "GENERATED, PAGE " PC-E " LINE " LC-E.
