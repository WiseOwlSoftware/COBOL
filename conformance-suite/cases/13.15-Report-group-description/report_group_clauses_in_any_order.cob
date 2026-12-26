      *>--- conformance-case
      *> id: report_group_clauses_in_any_order
      *> rules: [FMT-13.15.2, SR-13.15.3-2, 2014-SR-13.15.2-2,
      *>    2002-SR-13.13.2-2, DOC-A.4.11-11,
      *>    DOC-A.4.11-16, DOC-A.4.11-17, 2002-SR-13.13.2-17,
      *>    DOC-A.4.11-15, 2002-SR-13.16.52.2-1, 2014-SR-13.18.54.2-1,
      *>    SR-13.18.54.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.15.3 SR2: "The entry-name clause shall immediately
      *> follow the level-number. All other clauses may be written in
      *> any order." D1 writes the clauses of each entry in the order
      *> of §2023:13.15.2 and D2 the same clauses in reverse. Between
      *> them the entries have every clause of the format, and the
      *> entry-name clause as a data-name, as FILLER and left out.
      *> The file is the implementor's, so the effect is read in the
      *> LINE-COUNTER and in a sum counter:
      *> W-P = 1: D1 begins on line 3, FIRST DETAIL, its second line is
      *>   4 and NEXT GROUP PLUS 2 gives 6. D2 has lines 7 and 8: 10.
      *> W-P = 2: the first line is absent (PRESENT WHEN). D1 has line
      *>   11 and gives 13, D2 line 14 and gives 16.
      *> S1 sums K1 and K2: 5 + 6 + 7 + 8 = 26; S2 the same: 26.
      *> Fails if an entry of one order is refused, or if a clause is
      *> without its effect in one of the two orders.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RGFORM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RGFORM1.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  W-P PIC 9 VALUE 1.
       01  W-N PIC S9(3) VALUE 5.
       01  W-X PIC X(4) VALUE "AB".
       01  W-D PIC 9 VALUE 2.
       01  W-G.
           05  W-T PIC 9 OCCURS 3 TIMES VALUE 7.
       01  E PIC ZZ9.
       REPORT SECTION.
       RD  R1 CONTROL IS FINAL
           PAGE LIMIT IS 60 LINES HEADING 1 FIRST DETAIL 3
               LAST DETAIL 50 FOOTING 55.
       01  D1 TYPE IS DETAIL NEXT GROUP IS PLUS 2.
           02  LINE PLUS 1 PRESENT WHEN W-P = 1.
               03  FILLER PIC S9(3) USAGE IS DISPLAY
                   SIGN IS LEADING SEPARATE COLUMN 1
                   SOURCE W-N GROUP INDICATE.
               03  PIC X(6) JUSTIFIED RIGHT COLUMN 6 SOURCE W-X.
               03  PIC ZZ9 COLUMN 14 BLANK WHEN ZERO SOURCE W-N.
               03  PIC N(2) USAGE IS NATIONAL COLUMN 20
                   VALUE N"XY".
           02  LINE PLUS 1.
               03  K1 PIC 9(3) COLUMN 1 SOURCE W-N.
               03  PIC 9 COLUMN 30 SOURCE W-T (V1)
                   OCCURS 1 TO 3 TIMES DEPENDING ON W-D STEP 2
                   VARYING V1 FROM 1 BY 1.
       01  D2 NEXT GROUP IS PLUS 2 TYPE IS DETAIL.
           02  PRESENT WHEN W-P = 1 LINE PLUS 1.
               03  FILLER GROUP INDICATE
                   SOURCE W-N COLUMN 1 SIGN IS LEADING SEPARATE
                   USAGE IS DISPLAY PIC S9(3).
               03  SOURCE W-X COLUMN 6 JUSTIFIED RIGHT PIC X(6).
               03  SOURCE W-N BLANK WHEN ZERO COLUMN 14 PIC ZZ9.
               03  VALUE N"XY" COLUMN 20 USAGE IS NATIONAL
                   PIC N(2).
           02  LINE PLUS 1.
               03  K2 SOURCE W-N COLUMN 1 PIC 9(3).
               03  VARYING V2 FROM 1 BY 1
                   OCCURS 1 TO 3 TIMES DEPENDING ON W-D STEP 2
                   SOURCE W-T (V2) COLUMN 30 PIC 9.
       01  TYPE CONTROL FOOTING FINAL.
           02  LINE PLUS 1.
               03  S1 PIC 9(4) COLUMN 1 SUM K1 K2.
               03  S2 SUM K1 K2 COLUMN 10 PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           INITIATE R1.
           GENERATE D1.
           PERFORM SHOW-LINE.
           MOVE 6 TO W-N.
           GENERATE D2.
           PERFORM SHOW-LINE.
           MOVE 2 TO W-P.
           MOVE 7 TO W-N.
           GENERATE D1.
           PERFORM SHOW-LINE.
           MOVE 8 TO W-N.
           GENERATE D2.
           PERFORM SHOW-LINE.
           MOVE S1 TO E.
           DISPLAY "SUM " E.
           MOVE S2 TO E.
           DISPLAY "SUM " E.
           TERMINATE R1.
           CLOSE F1.
           STOP RUN.
       SHOW-LINE.
           MOVE LINE-COUNTER TO E.
           DISPLAY "LINE " E.
