      *>--- conformance-case
      *> id: pb7034_report_group_types_85
      *> rules: [1985-SR-XIII.3.20.3-1, 1985-SR-XIII.3.20.3-2,
      *>    1985-SR-XIII.3.20.3-4, 1985-SR-XIII.3.20.3-5,
      *>    1985-SR-XIII.3.20.3-6, 1985-SR-XIII.4.3.3-2,
      *>    1985-GR-XIII.4.3.4-1, 1985-GR-XIII.4.7.4-5,
      *>    1985-FMT-XIII.3.9.2, 1985-FMT-XIII.3.20.2,
      *>    1985-GR-XIII.4.3.4-5, 1985-GR-XIII.4.3.4-6]
      *> accept: [85]
      *> requires: [A.1-159, A.4.11]
      *> source-format: fixed
      *>---
      *> clause XIII.3.20.3 SR1 - the abbreviations RH, PH, CH, DE,
      *> CF, PF and RF (R2 uses them, R1 the full phrases); SR2 - a
      *> report heading, page heading, control heading FINAL, control
      *> footing FINAL, page footing and report footing each once per
      *> report; SR4 - each control name is in the CONTROL clause; SR5
      *> - SOURCE clauses of the footing and page groups name WS-A,
      *> WS-B and WS-C, never a group holding a control item or a part
      *> of one; SR6 - R2 is generated with GENERATE report-name and
      *> holds one detail group; clause XIII.3.20.4 GR13 - a control
      *> footing SOURCE shows the prior control value; clause
      *> XIII.4.3.3 SR2 - GENERATE report-name for a report with
      *> CONTROL, one detail and body groups; clause XIII.4.3.4 GR1 -
      *> a summary report presents no detail group; clause XIII.4.7.4
      *> GR5 - TERMINATE R1 R2 is TERMINATE R1 then TERMINATE R2.
      *> DERIVATION. GENERATE D1 (WS-A X) is the chronologically first
      *> for R1: report heading, page heading, the control heading
      *> FINAL, the control heading of WS-A, then the detail (clause
      *> XIII.4.3.4 GR5): RH1 PH1 CHF1 CHA1 X DE1 X. WS-A becomes Y:
      *> GENERATE D1 finds a control break, processes the control
      *> footing CFA1 with the prior value X, then the heading CHA1
      *> with the current Y, then the detail: CFA1 X, CHA1 Y, DE1 Y
      *> (GR6, GR13a and c). GENERATE R2 (WS-B P) presents RH2 PH2
      *> CHF2 CHA2 P and no detail (GR5d with GR11d of clause
      *> XIII.3.20.4); the second (P) presents nothing; WS-B becomes Q
      *> and the third presents CFA2 P (prior) and CHA2 Q. TERMINATE
      *> R1 R2 ends R1 then R2: control footings from the minor one
      *> with the prior value as though the highest control broke
      *> (GR13b: Y, Q), then the page footing, then the report
      *> footing: CFA1 Y, CFF1, PF1 Z, RF1; CFA2 Q, CFF2, PF2 Z, RF2.
      *> The read-back shows eight positions per line; every group
      *> sits inside its page region (clause XIII.3.8.5 Table 1), so
      *> the report stays on one page.
      *> Fails to translate if a TYPE form, the abbreviation or the
      *> GENERATE report-name is refused; or with other lines or
      *> another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7034H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-LF SYM-CR SYM-FF ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "PB7034H.RPT".
           SELECT CHK ASSIGN TO "PB7034H.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORTS ARE R1 R2.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(40) VALUE SPACES.
       01  WS-A    PIC X     VALUE "X".
       01  WS-B    PIC X     VALUE "P".
       01  WS-C    PIC X     VALUE "Z".
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL WS-A
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 6
           LAST DETAIL 12 FOOTING 14.
       01  RH1 TYPE IS REPORT HEADING LINE NUMBER IS 1.
           02  COLUMN 1 PIC X(3) VALUE "RH1".
       01  PH1 TYPE IS PAGE HEADING LINE NUMBER IS 3.
           02  COLUMN 1 PIC X(3) VALUE "PH1".
       01  CHF1 TYPE IS CONTROL HEADING FINAL
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CHF1".
       01  CH1 TYPE IS CONTROL HEADING WS-A
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CHA1".
           02  COLUMN 6 PIC X SOURCE WS-A.
       01  D1 TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE1".
           02  COLUMN 6 PIC X SOURCE WS-A.
       01  CFA1 TYPE IS CONTROL FOOTING WS-A
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CFA1".
           02  COLUMN 6 PIC X SOURCE WS-A.
       01  CFF1 TYPE IS CONTROL FOOTING FINAL
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CFF1".
       01  PF1 TYPE IS PAGE FOOTING LINE NUMBER IS 15.
           02  COLUMN 1 PIC X(3) VALUE "PF1".
           02  COLUMN 6 PIC X SOURCE WS-C.
       01  RF1 TYPE IS REPORT FOOTING LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF1".
       RD  R2 CONTROLS ARE FINAL WS-B
           PAGE LIMIT IS 20 LINES HEADING 1 FIRST DETAIL 6
           LAST DETAIL 12 FOOTING 14.
       01  RH2 TYPE IS RH LINE NUMBER IS 1.
           02  COLUMN 1 PIC X(3) VALUE "RH2".
       01  PH2 TYPE IS PH LINE NUMBER IS 3.
           02  COLUMN 1 PIC X(3) VALUE "PH2".
       01  CHF2 TYPE IS CH FINAL
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CHF2".
       01  CH2 TYPE IS CH WS-B
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CHA2".
           02  COLUMN 6 PIC X SOURCE WS-B.
       01  D2 TYPE IS DE LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE2".
           02  COLUMN 6 PIC X SOURCE WS-B.
       01  CFA2 TYPE IS CF WS-B
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CFA2".
           02  COLUMN 6 PIC X SOURCE WS-B.
       01  CFF2 TYPE IS CF FINAL
               LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(4) VALUE "CFF2".
       01  PF2 TYPE IS PF LINE NUMBER IS 15.
           02  COLUMN 1 PIC X(3) VALUE "PF2".
           02  COLUMN 6 PIC X SOURCE WS-C.
       01  RF2 TYPE IS RF LINE NUMBER IS PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "RF2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           INITIATE R1 R2.
           GENERATE D1.
           MOVE "Y" TO WS-A.
           GENERATE D1.
           GENERATE R2.
           GENERATE R2.
           MOVE "Q" TO WS-B.
           GENERATE R2.
           TERMINATE R1 R2.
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
               DISPLAY "[" WS-LINE(1:8) "]"
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           END-IF.
