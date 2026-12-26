      *>--- conformance-case
      *> id: group_indicate_minor_and_major_break_85
      *> rules: [1985-GR-XIII.3.13.4-1, GR-13.18.28.4-1,
      *>    2014-GR-13.18.28.3-1, 2002-GR-13.16.26.3-1]
      *> accept: {from: 85}
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.13.4 GR1 c: the item is presented "On the first
      *> presentation of the detail report group after every control
      *> break"; §2023:13.18.28.4 GR1 c (§2014:13.18.28.3, §2002:
      *> 13.16.26.3): "Any control break, if the report description
      *> contains a CONTROL clause."
      *> The report has two controls, K1 (major) and K2
      *> (minor), no control group and no PAGE clause.
      *> DERIVATION. K1 K2 of the six GENERATE statements: A1 A1 A2 A2
      *> B2 B2. The first is the first presentation in the report (GR1
      *> a); at the third only the minor control changes, at the fifth
      *> only the major one: HD stands at 1, 3 and 5, spaces at 2, 4
      *> and 6.
      *> Fails if the item is presented again at a break of the first
      *> control of the clause only (no HD at 3), or of the last only
      *> (no HD at 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1022H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "M1022H.TXT".
           SELECT CHK ASSIGN TO "M1022H.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  K1      PIC X     VALUE SPACE.
       01  K2      PIC 9     VALUE 0.
       01  N       PIC 9     VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROLS ARE K1 K2.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "HD" GROUP INDICATE.
           02  COLUMN 4 PIC 9 SOURCE N.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE "A" TO K1.
           MOVE 1 TO K2.
           MOVE 1 TO N.
           GENERATE D1.
           MOVE 2 TO N.
           GENERATE D1.
           MOVE 2 TO K2.
           MOVE 3 TO N.
           GENERATE D1.
           MOVE 4 TO N.
           GENERATE D1.
           MOVE "B" TO K1.
           MOVE 5 TO N.
           GENERATE D1.
           MOVE 6 TO N.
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
               DISPLAY "[" WS-LINE(1:4) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
