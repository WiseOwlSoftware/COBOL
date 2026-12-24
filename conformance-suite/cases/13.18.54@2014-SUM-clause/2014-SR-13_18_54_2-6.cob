      *>--- conformance-case
      *> id: 2014-SR-13_18_54_2-6
      *> rules: [2014-SR-13.18.54.2-6]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.54.2 SR6 (SUM clause). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft for 2014-SR-13.18.54.2-6: expression and identifier addends from the file, local-storage and linkage sections
      *> portable: unverified
      *> source-format: fixed
       IDENTIFICATION DIVISION.
       PROGRAM-ID. H1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "H1.TXT".
           SELECT CHK ASSIGN TO "H1.TXT".
           SELECT INF ASSIGN TO "H1.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       FD  INF.
       01  FR PIC 9.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01 X PIC 9 VALUE 0.
       LOCAL-STORAGE SECTION.
       01 LS PIC 9.
       LINKAGE SECTION.
       01 LK PIC 9 BASED.
       REPORT SECTION.
       RD  R CONTROL FINAL.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC ZZ9 SUM (FR * 1).
           02  COLUMN 5 PIC ZZ9 SUM (LS * 1).
           02  COLUMN 9 PIC ZZ9 SUM (LK * 1).
           02  COLUMN 13 PIC ZZ9 SUM FR.
           02  COLUMN 17 PIC ZZ9 SUM LK.
       PROCEDURE DIVISION.

       MAIN-PARA.
           OPEN OUTPUT PRT.
           OPEN OUTPUT INF.
           INITIATE R.
           MOVE 2 TO FR. MOVE 3 TO LS. MOVE 4 TO X.
           SET ADDRESS OF LK TO ADDRESS OF X.
           GENERATE DL.
           GENERATE DL.
           TERMINATE R.
           CLOSE PRT.
           PERFORM SHOW-FILE.
           STOP RUN.
       SHOW-FILE.
           OPEN INPUT CHK.
           MOVE "N" TO WS-EOF
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D AND CHK-REC NOT = SYM-X0C
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE(1:30) "]"
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
