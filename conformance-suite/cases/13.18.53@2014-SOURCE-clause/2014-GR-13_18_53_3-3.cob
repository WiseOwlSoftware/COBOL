      *>--- conformance-case
      *> id: 2014-GR-13_18_53_3-3
      *> rules: [2014-GR-13.18.53.3-3]
      *> accept: [2014]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.18.53.3 GR3 (SOURCE clause). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r14 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-13.18.53.3-3: an unprintable SOURCE entry that no SUM names causes no action; a summed and a printable one do (order of the two not asserted)
      *> portable: unverified
      *> source-format: fixed
       IDENTIFICATION DIVISION.
       FUNCTION-ID. UF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FLAGS PIC XXX EXTERNAL.
       LINKAGE SECTION.
       01 P PIC 9.
       01 RV PIC 9.
       PROCEDURE DIVISION USING P RETURNING RV.
       UF-PARA.
           MOVE "Y" TO FLAGS(P:1).
           MOVE P TO RV.
       END FUNCTION UF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C
               ARE 11 14 13.
       REPOSITORY.
           FUNCTION UF.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P1.TXT".
           SELECT CHK ASSIGN TO "P1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01 FLAGS PIC XXX EXTERNAL.
       01 K1 PIC 9 VALUE 1.
       01 K2 PIC 9 VALUE 2.
       01 K3 PIC 9 VALUE 3.
       REPORT SECTION.
       RD  R CONTROL FINAL.
       01  DL TYPE DE LINE PLUS 1.
           02  PIC 9 SOURCE FUNCTION UF(K1).
           02  HID PIC 9 SOURCE FUNCTION UF(K2).
           02  COLUMN 1 PIC 9 SOURCE FUNCTION UF(K3).
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC ZZ9 SUM HID.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           MOVE "NNN" TO FLAGS.
           INITIATE R.
           GENERATE DL.
           TERMINATE R.
           DISPLAY "CALLED " FLAGS.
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
