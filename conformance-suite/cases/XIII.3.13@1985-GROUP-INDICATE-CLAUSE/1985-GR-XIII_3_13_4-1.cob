      *>--- conformance-case
      *> id: 1985-GR-XIII_3_13_4-1
      *> rules: [1985-GR-XIII.3.13.4-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> The page has three lines. AA is presented at the first GENERATE
      *> (1), after the control breaks at 3 and 8, and after the page
      *> advances at 4 and 7: a second break and a second page advance
      *> present it again. The other details have spaces.
      *> Pages 4 and 5 have one presentation of DL and two of the
      *> second detail, DL2. "On the first presentation of the detail
      *> report group after every page advance": each detail has a first
      *> presentation of its own, so EE stands on line 2 of both pages,
      *> though DL was presented on the page before it, and not on line
      *> 3. Fails if the two details share one indication.
      *> §1985:XIII.3.13.4 GR1 (THE GROUP INDICATE CLAUSE). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GRPIND.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTFILE.
           SELECT IN-FILE ASSIGN TO RPTFILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  IN-FILE
           RECORD CONTAINS 1 CHARACTERS.
       01  IN-CH PIC X.
       WORKING-STORAGE SECTION.
       01  WS-K PIC X VALUE "A".
       01  WS-N PIC 9 VALUE 0.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(20) VALUE SPACES.
       01  WS-LEN PIC 99 VALUE 0.
       REPORT SECTION.
       RD  RPT
           CONTROL IS WS-K
           PAGE LIMIT IS 3 LINES.
       01  DL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XX VALUE "AA" GROUP INDICATE.
           05  COLUMN NUMBER IS 4 PIC 9 SOURCE WS-N.
       01  DL2 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC XX VALUE "EE" GROUP INDICATE.
           05  COLUMN NUMBER IS 4 PIC 9 SOURCE WS-N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           MOVE 1 TO WS-N.
           GENERATE DL.
           MOVE 2 TO WS-N.
           GENERATE DL.
           MOVE "B" TO WS-K.
           MOVE 3 TO WS-N.
           GENERATE DL.
           MOVE 4 TO WS-N.
           GENERATE DL.
           MOVE 5 TO WS-N.
           GENERATE DL.
           MOVE 6 TO WS-N.
           GENERATE DL.
           MOVE 7 TO WS-N.
           GENERATE DL.
           MOVE "C" TO WS-K.
           MOVE 8 TO WS-N.
           GENERATE DL.
           MOVE 9 TO WS-N.
           GENERATE DL.
           MOVE 0 TO WS-N.
           GENERATE DL.
           MOVE 1 TO WS-N.
           GENERATE DL2.
           MOVE 2 TO WS-N.
           GENERATE DL2.
           MOVE 3 TO WS-N.
           GENERATE DL.
           MOVE 4 TO WS-N.
           GENERATE DL2.
           MOVE 5 TO WS-N.
           GENERATE DL2.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           OPEN INPUT IN-FILE.
           PERFORM READ-PARA UNTIL WS-EOF = "Y".
           PERFORM SHOW-PARA.
           CLOSE IN-FILE.
           STOP RUN.
       READ-PARA.
           READ IN-FILE AT END MOVE "Y" TO WS-EOF.
           IF WS-EOF = "N"
               IF IN-CH < SPACE
                   PERFORM SHOW-PARA
               ELSE
                   ADD 1 TO WS-LEN
                   MOVE IN-CH TO WS-LINE (WS-LEN:1).
       SHOW-PARA.
           IF WS-LEN > 0
               DISPLAY WS-LINE
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-LEN.
