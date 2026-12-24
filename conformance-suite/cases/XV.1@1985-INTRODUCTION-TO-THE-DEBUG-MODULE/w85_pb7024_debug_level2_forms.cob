      *>--- conformance-case
      *> id: w85_pb7024_debug_level2_forms
      *> rules: [1985-GR-XV.1.2-p2, 1985-FMT-XV.3.2.2]
      *> accept: [85]
      *> requires: [use-for-debugging-removed-2002]
      *> source-format: fixed
      *>---
      *> Refuter's witness (kb/Work PB7024, PB7141): "Debug level 2
      *> provides the full COBOL debugging facility" (XV.1.2 p2).
      *> The level-2 operands of USE FOR DEBUGGING (the boxed
      *> ALL REFERENCES OF identifier-1, identifier-1 and
      *> file-name-1, XV.3.2.2) are accepted. The sections write
      *> only SEEN and HITS, which nothing displays, so the lines
      *> below are the same with the object time switch on or off
      *> (XV.1.3.4 p1). It also writes the ALL REFERENCES OF phrase
      *> and the identifier and file-name operands of the general
      *> format (§1985:XV.3.2.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85DBL2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT DBGF ASSIGN TO "W85DBL2F".
       DATA DIVISION.
       FILE SECTION.
       FD  DBGF.
       01  DBGF-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SEEN  PIC X(30) VALUE SPACES.
       01  HITS  PIC 9(4) VALUE ZERO.
       01  WA    PIC X(3) VALUE "AAA".
       01  WB    PIC X(3) VALUE "BBB".
       01  TBL-GROUP.
           05 TBL PIC X OCCURS 3 TIMES VALUE "-".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG1 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF WA WB TBL.
       D1-BODY.
           MOVE DEBUG-NAME TO SEEN.
           ADD 1 TO HITS.
       DBG2 SECTION.
           USE FOR DEBUGGING ON DBGF.
       D2-BODY.
           MOVE DEBUG-CONTENTS TO SEEN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE "XYZ" TO WA.
           MOVE WA TO WB.
           MOVE "Q" TO TBL (2).
           OPEN OUTPUT DBGF.
           MOVE WB TO DBGF-REC.
           WRITE DBGF-REC.
           CLOSE DBGF.
           DISPLAY WA " " WB " " TBL-GROUP.
           DISPLAY "DONE".
           STOP RUN.
