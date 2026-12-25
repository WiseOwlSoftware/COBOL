      *>--- conformance-case
      *> id: report_item_sign_without_clause_no_position_85
      *> rules: [1985-GR-XIII.3.17.4-2]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.17.4 GR2: for an item with S in its PICTURE and
      *> no SIGN clause "General rule 3 does not apply to such signed
      *> numeric data items". GR3 b is the rule by which the S "is
      *> counted in determining the size of the item"; without it the S
      *> is no position (§1985:VI.5.9.4 GR8d: "is not counted in
      *> determining the size").
      *> DERIVATION. PIC S99 in column 1 so occupies columns 1 and 2,
      *> and the bar may stand in column 3. Only the third character of
      *> the line is shown: the representation of the sign of -7 is the
      *> implementor's.
      *> Fails if the S takes a position: the bar is refused as an
      *> overlap, or it is not in column 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022J.TXT".
           SELECT CHK ASSIGN TO "M1022J.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-V    PIC S99   VALUE -7.
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC S99 SOURCE WS-V.
           02  COLUMN 3 PIC X VALUE "|".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE PRT.
           PERFORM READ-BACK.
           STOP RUN.
       READ-BACK.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           PERFORM SHOW-LINE.
       TAKE-BYTE.
           IF CHK-REC = SYM-LF OR CHK-REC = SYM-FF
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-CR
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(3:1) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
