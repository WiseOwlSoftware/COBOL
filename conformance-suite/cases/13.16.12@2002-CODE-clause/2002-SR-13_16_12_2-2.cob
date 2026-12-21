      *>--- conformance-case
      *> id: 2002-SR-13_16_12_2-2
      *> rules: [2002-SR-13.16.12.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:13.16.12.2 SR2 (CODE clause). A refusal: the rule forbids
      *> line 25 of the program below, and WiseOwl refuses it at 2002
      *> with COBOL2713 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2002 w2 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CODECD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "codecd.txt".
           SELECT CHK ASSIGN TO "codecd.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       COMMUNICATION SECTION.
       CD  CDOUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS TL
           STATUS KEY IS SK
           ERROR KEY IS EK
           SYMBOLIC DESTINATION IS SD1.
       01  CDREC.
           05 CD-CODE PIC X.
       REPORT SECTION.
       RD  R-B CODE IS TL
           PAGE LIMIT IS 4 LINES HEADING 1 FIRST DETAIL 2
           LAST DETAIL 3 FOOTING 3.
       01  DE-B TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X(2) VALUE "DD".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Q" TO CD-CODE.
           MOVE "ZZ" TO SD1.
           OPEN OUTPUT RPT.
           INITIATE R-B.
           GENERATE DE-B.
           TERMINATE R-B.
           CLOSE RPT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END
                     IF CHK-REC NOT = X"0A" AND CHK-REC NOT = X"0D"
                       DISPLAY CHK-REC WITH NO ADVANCING
                     END-IF
               END-READ
           END-PERFORM.
           CLOSE CHK.
           DISPLAY " ".
           STOP RUN.
