      *>--- conformance-case
      *> id: suite23_value_every_use
      *> rules: [GR-13.18.63.1-p1]
      *> accept: {from: 2023}
      *> requires: [A.1-159, A.4.4, A.4.11, A.4.14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:13.18.63.1 lists what the VALUE clause gives: the
      *> initial value of a working-storage and of a local-storage
      *> item (L, 1 again at each activation of S23VUS2), the value of
      *> an INITIALIZE statement TO VALUE, of ALLOCATE INITIALIZED,
      *> of the elements that OCCURS INITIALIZED adds to a table, the
      *> values of a condition-name, the value of a report item and
      *> the values VALIDATE checks. The screen section's is not
      *> shown: a screen is no part of a program's output.
      *> Fails if one of these does not take the literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-FF SYM-CR
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "S23VUSE.TXT".
           SELECT CHK ASSIGN TO "S23VUSE.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "work".
           88  W-ON VALUE "work".
       01  B BASED.
           05  B-1 PIC X(4) VALUE "base".
       01  T-G.
           05  T PIC X(2) OCCURS DYNAMIC CAPACITY IN T-CAP TO 5
               INITIALIZED VALUE "dy".
       01  V.
           05  V-1 PIC 9.
               88  VALUES 1 THRU 3 ARE VALID.
       01  S PIC X VALIDATE-STATUS "E" WHEN ERROR ON CONTENT FOR V-1
             VALIDATE-STATUS "N" WHEN NO ERROR ON CONTENT FOR V-1.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(4)  VALUE SPACES.
       REPORT SECTION.
       RD  R.
       01  D TYPE DETAIL LINE PLUS 1.
           03  COLUMN 1 PIC X(4) VALUE "repo".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "WORKING-STORAGE " W.
           CALL "S23VUS2".
           CALL "S23VUS2".
           MOVE "xxxx" TO W.
           IF NOT W-ON DISPLAY "CONDITION FALSE" END-IF.
           INITIALIZE W ALL TO VALUE.
           DISPLAY "INITIALIZE      " W.
           IF W-ON DISPLAY "CONDITION TRUE" END-IF.
           ALLOCATE B INITIALIZED.
           DISPLAY "ALLOCATE        " B-1.
           SET T-CAP TO 2.
           DISPLAY "OCCURS          " T (1) T (2).
           OPEN OUTPUT PRT.
           INITIATE R.
           GENERATE D.
           TERMINATE R.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           DISPLAY "REPORT          " WS-LINE.
           MOVE 3 TO V-1.
           VALIDATE V.
           DISPLAY "VALIDATE 3      " S.
           MOVE 4 TO V-1.
           VALIDATE V.
           DISPLAY "VALIDATE 4      " S.
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC NOT = SYM-LF AND NOT = SYM-FF AND NOT = SYM-CR
               ADD 1 TO WS-I
               IF WS-I NOT > 4
                   MOVE CHK-REC TO WS-LINE (WS-I:1)
               END-IF
           END-IF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VUS2.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  L   PIC 9 VALUE 1.
       01  L-E PIC 9.99.
       PROCEDURE DIVISION.
       SUB-P.
           MOVE L TO L-E.
           DISPLAY "LOCAL-STORAGE   " L-E.
           ADD 1 TO L.
           GOBACK.
       END PROGRAM S23VUS2.
       END PROGRAM S23VUSE.
