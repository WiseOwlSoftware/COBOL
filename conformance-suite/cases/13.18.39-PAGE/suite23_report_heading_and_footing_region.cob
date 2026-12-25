      *>--- conformance-case
      *> id: suite23_report_heading_and_footing_region
      *> rules: [GR-13.18.39.4-4, 2014-GR-13.18.39.3-4,
      *>    2002-GR-13.16.37.3-4, FMT-13.8.2, 2002-GR-13.16.55.3-8,
      *>    2014-GR-13.18.57.3-8, GR-13.18.57.4-8, 2002-GR-13.16.55.3-7,
      *>    2014-GR-13.18.57.3-7, GR-13.18.57.4-7,
      *>    2002-GR-13.16.37.3-2, 2014-GR-13.18.39.3-2,
      *>    GR-13.18.39.4-2]
      *> accept: {from: 2002}
      *> requires: [A.1-159, A.1-159-page, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.4 GR4: a report heading or report footing on a
      *> page by itself may be anywhere from the HEADING integer to
      *> the page limit; otherwise it is constrained as a page heading
      *> or a page footing is. HEADING 2, FIRST DETAIL 6, LAST DETAIL
      *> 12, FOOTING 15, page limit 20.
      *> Report A: the heading has a page of its own (NEXT GROUP NEXT
      *> PAGE) and lines 2, 9 and 20; so has the footing (LINE 2 ON
      *> NEXT PAGE), lines 2, 9 and 20: both are in the regions of the
      *> details and of the page footing.
      *> Report B: the heading is on lines 2 and 5, before FIRST
      *> DETAIL; the footing on 16 and 20, after FOOTING.
      *> The print file is read back; each line that is not blank is
      *> shown with its page and its line.
      *> Fails if a line of a report group with a page of its own is
      *> refused or moved, or another group is put on that page.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23RHRF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRA ASSIGN TO "S23RHRFA.TXT".
           SELECT PRB ASSIGN TO "S23RHRFB.TXT".
           SELECT CHK ASSIGN USING W-NAME.
       DATA DIVISION.
       FILE SECTION.
       FD  PRA REPORT IS A.
       FD  PRB REPORT IS B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W-NAME PIC X(12).
       01  W-EOF  PIC X.
       01  W-I    PIC 99.
       01  W-LINE PIC X(8).
       01  W-PN   PIC 99.
       01  W-LN   PIC 99.
       01  W-PE   PIC Z9.
       01  W-LE   PIC Z9.
       REPORT SECTION.
       RD  A PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 6
           LAST DETAIL 12 FOOTING 15.
       01  TYPE REPORT HEADING NEXT GROUP NEXT PAGE.
           03  LINE 2.
               05  COLUMN 1 PIC X(3) VALUE "RH1".
           03  LINE 9.
               05  COLUMN 1 PIC X(3) VALUE "RH2".
           03  LINE 20.
               05  COLUMN 1 PIC X(3) VALUE "RH3".
       01  D-A TYPE DETAIL LINE 6.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  TYPE REPORT FOOTING.
           03  LINE 2 ON NEXT PAGE.
               05  COLUMN 1 PIC X(3) VALUE "RF1".
           03  LINE 9.
               05  COLUMN 1 PIC X(3) VALUE "RF2".
           03  LINE 20.
               05  COLUMN 1 PIC X(3) VALUE "RF3".
       RD  B PAGE LIMIT 20 LINES HEADING 2 FIRST DETAIL 6
           LAST DETAIL 12 FOOTING 15.
       01  TYPE REPORT HEADING.
           03  LINE 2.
               05  COLUMN 1 PIC X(3) VALUE "RH1".
           03  LINE 5.
               05  COLUMN 1 PIC X(3) VALUE "RH2".
       01  D-B TYPE DETAIL LINE 6.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       01  TYPE REPORT FOOTING.
           03  LINE 16.
               05  COLUMN 1 PIC X(3) VALUE "RF1".
           03  LINE 20.
               05  COLUMN 1 PIC X(3) VALUE "RF2".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRA PRB.
           INITIATE A B.
           GENERATE D-A.
           GENERATE D-B.
           TERMINATE A B.
           CLOSE PRA PRB.
           DISPLAY "A PAGE OF ITS OWN".
           MOVE "S23RHRFA.TXT" TO W-NAME.
           PERFORM READ-BACK.
           DISPLAY "THE PAGE OF THE DETAIL".
           MOVE "S23RHRFB.TXT" TO W-NAME.
           PERFORM READ-BACK.
           STOP RUN.
       READ-BACK.
           MOVE "N" TO W-EOF.
           MOVE 1 TO W-PN W-LN.
           MOVE 0 TO W-I.
           MOVE SPACES TO W-LINE.
           OPEN INPUT CHK.
           PERFORM UNTIL W-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO W-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           EVALUATE TRUE
               WHEN CHK-REC = SYM-LF
                   PERFORM SHOW-LINE
                   ADD 1 TO W-LN
               WHEN CHK-REC = SYM-FF
                   PERFORM SHOW-LINE
                   ADD 1 TO W-PN
                   MOVE 1 TO W-LN
               WHEN CHK-REC = SYM-CR
                   CONTINUE
               WHEN OTHER
                   ADD 1 TO W-I
                   IF W-I NOT > 8
                       MOVE CHK-REC TO W-LINE (W-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF W-LINE NOT = SPACES
               MOVE W-PN TO W-PE
               MOVE W-LN TO W-LE
               DISPLAY W-PE " " W-LE " " W-LINE (1:3)
           END-IF.
           MOVE SPACES TO W-LINE.
           MOVE 0 TO W-I.
