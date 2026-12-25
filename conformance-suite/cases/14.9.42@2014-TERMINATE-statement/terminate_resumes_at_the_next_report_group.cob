      *>--- conformance-case
      *> id: terminate_resumes_at_the_next_report_group
      *> rules: [2014-GR-14.9.42.3-5, GR-14.9.46.4-5]
      *> accept: {from: 2014}
      *> requires: [A.1-159, A.3-46, A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:14.9.42.3 GR5 (§2023:14.9.46.4 GR5): "If a nonfatal
      *> exception condition is raised during the execution of a
      *> TERMINATE statement, execution resumes at the next report item,
      *> line, or report group, whichever follows in logical order."
      *> TERMINATE prints the control footing of K, the one of FINAL and
      *> the report footing. The page has 8 columns. The last item of the
      *> last line of the footing of K ends in column 9, so
      *> EC-REPORT-PAGE-WIDTH is set to exist and the line is truncated
      *> and printed (§2014:13.18.14.3 GR5). No item and no line of that
      *> group follows, so what follows in logical order is the next
      *> report group.
      *> The program reads the printed file and displays its lines that
      *> are not blank. A compiler that ends the TERMINATE at the
      *> condition leaves out FINAL and END.
       >>TURN EC-REPORT-PAGE-WIDTH CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7CTNG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D SYM-X0C ARE 11 14 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "R7CTNG.TXT".
           SELECT CHK ASSIGN TO "R7CTNG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       01  WS-TWO PIC 9 VALUE 1.
       01  WS-EOF PIC X VALUE "N".
       01  WS-LINE PIC X(10) VALUE SPACES.
       01  WS-I PIC 99 VALUE 0.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL K PAGE LIMIT 20 LINES 8 COLUMNS
           LAST DETAIL 12 FOOTING 16.
       01  DE1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(6) VALUE "DETAIL".
       01  TYPE CF K.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(4) VALUE "FOOT".
           02  LINE PLUS 1.
               03  COLUMN PLUS 1 PIC X(4) VALUE "WXYZ"
                   PRESENT WHEN WS-ON = 1.
               03  COLUMN PLUS 2 PIC X(4) VALUE "1234"
                   PRESENT WHEN WS-TWO = 1.
       01  TYPE CF FINAL LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "FINAL".
       01  TYPE RF LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "END".
       PROCEDURE DIVISION.
       DECLARATIVES.
       NF SECTION.
           USE AFTER EXCEPTION CONDITION EC-REPORT-PAGE-WIDTH.
       NF-P.
           DISPLAY "EC " FUNCTION EXCEPTION-STATUS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DE1
           DISPLAY "GENERATED"
           TERMINATE R1
           DISPLAY "TERMINATED"
           CLOSE PRT
           OPEN INPUT CHK
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM
           CLOSE CHK
           PERFORM SHOW-LINE
           STOP RUN.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A OR CHK-REC = SYM-X0C
                   OR CHK-REC = SYM-X0D
               PERFORM SHOW-LINE
               MOVE SPACES TO WS-LINE
               MOVE 0 TO WS-I
           ELSE
               ADD 1 TO WS-I
               MOVE CHK-REC TO WS-LINE (WS-I:1)
           END-IF.
       SHOW-LINE.
           IF WS-LINE NOT = SPACES DISPLAY "[" WS-LINE "]" END-IF.
