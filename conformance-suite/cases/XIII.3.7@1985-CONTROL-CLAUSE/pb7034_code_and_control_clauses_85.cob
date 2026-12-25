      *>--- conformance-case
      *> id: pb7034_code_and_control_clauses_85
      *> rules: [1985-SR-XIII.3.6.3-2, 1985-SR-XIII.3.7.3-3,
      *>    1985-GR-XIII.3.7.4-4, 1985-FMT-XIII.3.5.2,
      *>    1985-SR-XIII.3.5.3-2, 1985-GR-XIII.3.6.4-1]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.6.3 SR2 - CODE is specified for every report of
      *> the file (R1 and R2); clause XIII.3.6.4 GR1 - literal-1 is
      *> placed in the first two positions of each logical record, and
      *> GR2 - those two positions are not part of the print line;
      *> clause XIII.3.7.3 SR3 - the control data-name CTL-G is a
      *> group with no variable occurrence item subordinate to it;
      *> clause XIII.3.7.4 GR1 - CTL-G is the minor control, GR4 -
      *> FINAL the most inclusive; clause XIII.3.7.2 - CONTROLS
      *> written without ARE before FINAL.
      *> DERIVATION. CTL-G holds "XY". GENERATE 1 is the
      *> chronologically first: the control heading for FINAL is
      *> processed, then the detail (clause XIII.3.20.4 GR4, clause
      *> XIII.3.12.4 is not involved): lines HF and XY. GENERATE 2: no
      *> change of CTL-G, so only the detail XY. CTL-B becomes "Z";
      *> GENERATE 3: CTL-G changed, the highest level with a change is
      *> CTL-G itself (clause XIII.3.7.4 GR2), so the control footing
      *> of CTL-G is processed (FG) and the FINAL footing is not, then
      *> the detail XZ. TERMINATE produces every control footing from
      *> the minor one (FG, FF) (clause XIII.3.20.4 GR6). R2 then
      *> prints YY. Each record carries the CODE literal first: A1 for
      *> R1 and B2 for R2. The read-back shows four positions of each
      *> record.
      *> R2 writes its PAGE and CONTROL clauses before CODE: the order
      *> of the clauses is immaterial (clause XIII.3.5.3 SR2).
      *> Fails to translate if CODE on both reports, CONTROLS without
      *> ARE or a group control item is refused; or with other lines
      *> or no code.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034C.RPT".
           SELECT CHK ASSIGN TO "PB7034C.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  CTL-G.
           05  CTL-A PIC X VALUE "X".
           05  CTL-B PIC X VALUE "Y".
       REPORT SECTION.
       RD  R1 CODE "A1" CONTROLS FINAL CTL-G.
       01  CH-F TYPE CONTROL HEADING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "HF".
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE CTL-A.
           02  COLUMN 2 PIC X SOURCE CTL-B.
       01  CF-G TYPE CONTROL FOOTING CTL-G LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "FG".
       01  CF-F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "FF".
       RD  R2 PAGE LIMIT 20 LINES CONTROL FINAL CODE "B2".
       01  D2 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC XX VALUE "YY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE D1.
           GENERATE D1.
           MOVE "Z" TO CTL-B.
           GENERATE D1.
           TERMINATE R1.
           INITIATE R2.
           GENERATE D2.
           TERMINATE R2.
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
                   IF WS-I NOT > 40
                       MOVE CHK-REC TO WS-LINE(WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           IF WS-I > 0
               DISPLAY "[" WS-LINE(1:4) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
