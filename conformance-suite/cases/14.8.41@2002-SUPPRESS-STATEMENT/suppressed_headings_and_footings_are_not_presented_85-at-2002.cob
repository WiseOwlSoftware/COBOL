      *>--- conformance-case
      *> id: suppressed_headings_and_footings_are_not_presented_85-at-2002
      *> rules: [2002-GR-14.8.41.3-3, GR-14.9.45.4-3]
      *> accept: [2002, 2023]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.4 GR9 b., for "a report heading, page heading,
      *> control heading, page footing, or report footing report
      *> group": "If a SUPPRESS statement has been executed or if the
      *> report group is not printable, there is no further processing
      *> to be done for the report group."
      *> The USE procedures of the report heading, page heading, page
      *> footing and report footing each count one and execute
      *> SUPPRESS. The control heading and the detail have none: their
      *> two lines are the only ones of the report, and the count is 4.
      *> Fails if the line of a suppressed heading or footing is
      *> presented.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPHF85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "SUPHF85.TXT".
           SELECT CHK ASSIGN TO "SUPHF85.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 9     VALUE 0.
       01  WS-X-E  PIC Z9.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 10 FOOTING 12.
       01  RH-G TYPE REPORT HEADING LINE 1.
           03  COLUMN 1 PIC XX VALUE "RH".
       01  PH-G TYPE PAGE HEADING LINE 3.
           03  COLUMN 1 PIC XX VALUE "PH".
       01  CH-G TYPE CONTROL HEADING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "CH".
       01  DE-G TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "DE".
       01  PF-G TYPE PAGE FOOTING LINE 15.
           03  COLUMN 1 PIC XX VALUE "PF".
       01  RF-G TYPE REPORT FOOTING LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "RF".
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH SECTION.
           USE BEFORE REPORTING RH-G.
       U-RH-P.
           ADD 1 TO WS-X.
           SUPPRESS PRINTING.
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-P.
           ADD 1 TO WS-X.
           SUPPRESS PRINTING.
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-P.
           ADD 1 TO WS-X.
           SUPPRESS PRINTING.
       U-RF SECTION.
           USE BEFORE REPORTING RF-G.
       U-RF-P.
           ADD 1 TO WS-X.
           SUPPRESS PRINTING.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-G.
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
           MOVE WS-X TO WS-X-E.
           DISPLAY "SUPPRESSED" WS-X-E.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
               PERFORM SHOW-LINE
           ELSE
               ADD 1 TO WS-I
               IF WS-I NOT > 8
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
