      *>--- conformance-case
      *> id: pb7034_sum_counters_roll_forward_85
      *> rules: [1985-SR-XIII.3.19.3-1, 1985-SR-XIII.3.19.3-3,
      *>     1985-SR-XIII.3.19.3-5, 1985-GR-XIII.3.19.4-5,
      *>     1985-GR-XIII.3.19.4-6, 1985-GR-XIII.3.20.4-10]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.19.3 SR1 - the SUM operands WS-AMT (numeric)
      *> and TOT-A (a sum counter defined in a lower level control
      *> footing group); SR3 - SUM only in a control footing group;
      *> SR5 - the sum counter is referenced with the report-name as
      *> qualifier (TOT-A IN R1); clause XIII.3.19.4 GR5 - the data-
      *> name of the entry with SUM (TOT-A, TOT-F) names the sum
      *> counter and GR6 - Procedure Division statements may alter a
      *> sum counter; RESET FINAL is written without ON (clause
      *> XIII.3.19.2).
      *> DERIVATION. INITIATE zeroes every sum counter (clause
      *> XIII.3.19.4 GR12). GENERATE 1 (10) and 2 (20) subtotal WS-AMT
      *> into TOT-A: 10, 30 (GR9c, GR7: after control break processing
      *> and before the detail), each detail printed (10, 20). WS-A
      *> changes from P to Q: GENERATE 3 processes the control footing
      *> CF-A first: TOT-A rolls forward into TOT-F (30; clause
      *> XIII.3.19.4 GR9b), the USE procedure then adds 100, so 130 is
      *> printed (clause XIII.3.20.4 GR10 a to e), then TOT-A is reset
      *> to zero (GR10f). The detail follows after subtotalling 5 into
      *> TOT-A (05 printed). TERMINATE: CF-A again: roll forward 5
      *> into TOT-F (35), the USE adds 100 (105 printed), reset; then
      *> CF-F: its USE shows TOT-F 0035 before the line prints it
      *> (0035), then it resets.
      *> The read-back shows four positions of each line (the rest are
      *> spaces, clause XIII.3.11.4 GR3).
      *> Fails to translate if SUM, RESET FINAL or the sum counter
      *> qualifier is refused; or with another total, order or a
      *> counter not rolled forward.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034F.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034F.RPT".
           SELECT CHK ASSIGN TO "PB7034F.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A    PIC X     VALUE "P".
       01  WS-AMT  PIC 99    VALUE 0.
       01  WS-O    PIC 9999.
       01  WS-O-X  PIC X(4).
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-A.
       01  D1 TYPE DETAIL LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-AMT.
       01  CF-A TYPE CONTROL FOOTING WS-A LINE PLUS 1.
           02  TOT-A COLUMN 1 PIC 999 SUM WS-AMT.
       01  CF-F TYPE CONTROL FOOTING FINAL LINE PLUS 1.
           02  TOT-F COLUMN 1 PIC 9999 SUM TOT-A RESET FINAL.
       PROCEDURE DIVISION.
       DECLARATIVES.
       UA-SEC SECTION.
           USE BEFORE REPORTING CF-A.
       UA-PARA.
           ADD 100 TO TOT-A IN R1.
       UF-SEC SECTION.
           USE BEFORE REPORTING CF-F.
       UF-PARA.
           MOVE TOT-F IN R1 TO WS-O.
           MOVE WS-O TO WS-O-X.
           DISPLAY "TOT-F " WS-O-X.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1.
           MOVE 10 TO WS-AMT.
           GENERATE D1.
           MOVE 20 TO WS-AMT.
           GENERATE D1.
           MOVE "Q" TO WS-A.
           MOVE 5 TO WS-AMT.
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
