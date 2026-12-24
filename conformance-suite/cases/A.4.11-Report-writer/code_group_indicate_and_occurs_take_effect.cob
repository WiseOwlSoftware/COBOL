      *>--- conformance-case
      *> id: code_group_indicate_and_occurs_take_effect
      *> rules: [DOC-A.4.11-6, DOC-A.4.11-9, DOC-A.4.11-12,
      *>    2014-DOC-A.4.10-6, 2014-DOC-A.4.10-9,
      *>    2014-DOC-A.4.10-12]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:A.4.11 items 6, 9 and 12 (§2014:A.4.10): the CODE and
      *> GROUP INDICATE clauses and the OCCURS clause of a report group
      *> entry. Two reports write to one file, and the program reads
      *> the lines back; the characters that end a line are dropped.
      *> CODE: the literal of its report stands first in each record
      *>   (§2023:13.18.12.4 GR1).
      *> GROUP INDICATE: the line of G is present at the first GENERATE
      *>   of A-D after INITIATE only (§2023:13.18.28.4 GR1).
      *> OCCURS: the line of H is written twice, as if two entries
      *>   followed one another (§2023:13.18.38.4 GR10).
      *> GENERATE A-D gives G H H, B-D gives K, A-D again H H.
      *> Fails if a clause is read and not used: there is then no code,
      *> a second G, or one H at each GENERATE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RPTCGO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "RPTCGO1.TXT".
           SELECT CHK ASSIGN TO "RPTCGO1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORTS ARE R-A R-B.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(8)  VALUE SPACES.
       REPORT SECTION.
       RD  R-A CODE "A-".
       01  A-D TYPE DETAIL.
           02  LINE PLUS 1 COLUMN 1 PIC X VALUE "G" GROUP INDICATE.
           02  LINE PLUS 1 OCCURS 2 TIMES.
               03  COLUMN 1 PIC X VALUE "H".
       RD  R-B CODE "B-".
       01  B-D TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "K".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT RPT.
           INITIATE R-A.
           INITIATE R-B.
           GENERATE A-D.
           GENERATE B-D.
           GENERATE A-D.
           TERMINATE R-A.
           TERMINATE R-B.
           CLOSE RPT.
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
           EVALUATE TRUE
               WHEN CHK-REC = SYM-X0A OR SYM-X0C OR SYM-X0D
                   PERFORM SHOW-LINE
               WHEN OTHER
                   ADD 1 TO WS-I
                   IF WS-I NOT > 8
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
           END-EVALUATE.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES
               DISPLAY "[" WS-LINE "]"
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
