      *>--- conformance-case
      *> id: strong02_generate_resumes_at_the_next_line_and_group
      *> rules: [2002-GR-14.8.15.3-8, 2014-GR-14.9.15.3-8,
      *>    GR-14.9.16.4-8, 2002-FMT-10.5.1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.15.3 GR8 (§2014:14.9.15.3 GR8, §2023:14.9.16.4
      *> GR8): "If a non-fatal exception condition is raised during the
      *> execution of a GENERATE statement, execution resumes at the
      *> next report item, line, or report group, whichever follows in
      *> logical order." The function shows its argument and, for 1,
      *> gives back a non-fatal condition. The one report item of the
      *> control heading raises it, and the detail group follows; the
      *> last item of the first line of the detail raises it, and the
      *> second line follows. The USE procedure completes normally.
      *> Fails if the condition ends the presentation: ITEM 2 or ITEM 3
      *> is missing.
       FUNCTION-ID. S02GNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X.
       LINKAGE SECTION.
       01 N PIC 9.
       01 R PIC 9.
       PROCEDURE DIVISION USING N RETURNING R RAISING EC-USER-S02GN.
       P1.
           MOVE N TO E
           DISPLAY "ITEM " E
           MOVE N TO R
           IF N = 1 GOBACK RAISING EXCEPTION EC-USER-S02GN END-IF
           GOBACK.
       END FUNCTION S02GNF.
       PROGRAM-ID. S02GNP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION S02GNF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRINTED ASSIGN TO "s02gnp.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD PRINTED REPORT IS SALES.
       WORKING-STORAGE SECTION.
       01 PRICES.
          05 PRICE PIC 9 OCCURS 3 TIMES VALUE 5.
       01 REGION PIC X VALUE "A".
       REPORT SECTION.
       RD SALES CONTROL IS REGION.
       01 TYPE CONTROL HEADING REGION LINE PLUS 1.
          05 COLUMN 1 PIC 9 SOURCE PRICE(S02GNF(1)).
       01 A-DETAIL TYPE DETAIL.
          05 LINE PLUS 1.
             10 COLUMN 1 PIC 9 SOURCE PRICE(S02GNF(2)).
             10 COLUMN 5 PIC 9 SOURCE PRICE(S02GNF(1)).
          05 LINE PLUS 1.
             10 COLUMN 1 PIC 9 SOURCE PRICE(S02GNF(3)).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-USER-S02GN.
       D-1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRINTED
           INITIATE SALES
       >>TURN EC-USER-S02GN CHECKING ON
           GENERATE A-DETAIL
       >>TURN EC-USER-S02GN CHECKING OFF
           DISPLAY "AFTER GENERATE"
           TERMINATE SALES
           CLOSE PRINTED
           STOP RUN.
       END PROGRAM S02GNP.
