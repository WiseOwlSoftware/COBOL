      *>--- conformance-case
      *> id: use-procedure-runs-before-the-lines-are-formatted-85
      *> rules: [1985-GR-XIII.3.20.4-9]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.20.4 GR9 gives the steps for "a report heading,
      *> page heading, control heading, page footing, or report footing
      *> report group": in step a. "the USE procedure is executed", and
      *> after it, in step c., "the report writer control system formats
      *> the print lines and presents the report group". Each of the
      *> five groups prints WS-X, and each has a USE procedure that adds
      *> 10 to it first. WS-X is 1 at the start, so the five groups, in
      *> the order in which they are processed, print 11, 21, 31, 41
      *> and 51. Fails if the lines of a group are formatted before its
      *> USE procedure is executed (01, 11, 21, 31, 41).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. USEFMT85.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "USEFMT85.TXT".
           SELECT CHK ASSIGN TO "USEFMT85.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-X    PIC 99    VALUE 1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 999   VALUE 0.
       01  WS-LINE PIC X(8) VALUE SPACES.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 5
           LAST DETAIL 10 FOOTING 12.
       01  RH-G TYPE REPORT HEADING LINE 1.
           03  COLUMN 1 PIC XX VALUE "RH".
           03  COLUMN 4 PIC 99 SOURCE WS-X.
       01  PH-G TYPE PAGE HEADING LINE 3.
           03  COLUMN 1 PIC XX VALUE "PH".
           03  COLUMN 4 PIC 99 SOURCE WS-X.
       01  CH-G TYPE CONTROL HEADING FINAL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "CH".
           03  COLUMN 4 PIC 99 SOURCE WS-X.
       01  DE-G TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "DE".
       01  PF-G TYPE PAGE FOOTING LINE 15.
           03  COLUMN 1 PIC XX VALUE "PF".
           03  COLUMN 4 PIC 99 SOURCE WS-X.
       01  RF-G TYPE REPORT FOOTING LINE PLUS 1.
           03  COLUMN 1 PIC XX VALUE "RF".
           03  COLUMN 4 PIC 99 SOURCE WS-X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       U-RH SECTION.
           USE BEFORE REPORTING RH-G.
       U-RH-P.
           ADD 10 TO WS-X.
       U-PH SECTION.
           USE BEFORE REPORTING PH-G.
       U-PH-P.
           ADD 10 TO WS-X.
       U-CH SECTION.
           USE BEFORE REPORTING CH-G.
       U-CH-P.
           ADD 10 TO WS-X.
       U-PF SECTION.
           USE BEFORE REPORTING PF-G.
       U-PF-P.
           ADD 10 TO WS-X.
       U-RF SECTION.
           USE BEFORE REPORTING RF-G.
       U-RF-P.
           ADD 10 TO WS-X.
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
