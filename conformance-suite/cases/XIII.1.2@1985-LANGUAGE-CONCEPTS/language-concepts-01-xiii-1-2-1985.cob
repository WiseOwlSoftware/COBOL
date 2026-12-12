      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_1_2_2-p1
      *> rules: [1985-GR-XIII.1.2.2-p1]
      *> portable: unverified
      *>---
      *> §1985:XIII.1.2.2 p1 (LANGUAGE CONCEPTS). A refusal: the rule
      *> forbids line 33 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0899 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-17.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * REFUSAL twin of rw_ctr_ok_85.cob, one line changed:
      * PAGE-COUNTER referenced in a SUM clause, not a SOURCE clause (XIII.1.2.2).
      * CONTROL for the counter refusals (XIII.1.2.2-p1,
      * XIII.1.2.3-p1, SR-XIII.1.2.4-p1). TB is subscripted by a
      * working-storage item in a SOURCE clause; SC is a sum counter;
      * the procedure division reads LINE-COUNTER and writes
      * PAGE-COUNTER. Expected: T=B / LC 03 / PC 0007 / SC 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCTRX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rwctr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  TBV     PIC X(3) VALUE "ABC".
       01  TBR REDEFINES TBV.
           02  TB  PIC X OCCURS 3 TIMES.
       01  IX      PIC 9 VALUE 2.
       01  AMT     PIC 9 VALUE 5.
       01  W2      PIC 99.
       01  W4      PIC 9(4).
       01  W5      PIC 99.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE TB(IX).
       01  CF-1 TYPE CF FINAL LINE PLUS 1.
           02  SC COLUMN 1 PIC 99 SUM PAGE-COUNTER.
           02  COLUMN 5 PIC X SOURCE TB(IX).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           DISPLAY "T=" TB(IX).
           GENERATE DE-1.
           MOVE LINE-COUNTER TO W2.
           DISPLAY "LC " W2.
           MOVE 7 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W4.
           DISPLAY "PC " W4.
           MOVE SC TO W5.
           DISPLAY "SC " W5.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5924-page-counter-range-85
      *> rules: [1985-GR-XIII.1.2.2-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:XIII.1.2.2 (cite.py: OK): "must be capable of representing a range of values from 1 through 999999"
      *> PAGE-COUNTER holds 1 after INITIATE, takes 999998 from a MOVE and
      *> reaches 999999 at the next page advance: the top of its range.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pgctr85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W6      PIC 9(6) VALUE 0.
       01  W6-E PIC ZZZZZ9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 10.
       01  DE-1 TYPE DETAIL LINE 2.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO W6.
           MOVE W6 TO W6-E
           DISPLAY "A " W6-E.
           MOVE 999998 TO PAGE-COUNTER.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO W6.
           MOVE W6 TO W6-E
           DISPLAY "B " W6-E.
           MOVE 999999 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W6.
           MOVE W6 TO W6-E
           DISPLAY "C " W6-E.
           TERMINATE R-1.
           CLOSE PRT.
           EXIT PROGRAM.
       END PROGRAM PGCTR.
      *>--- test
      *> id: 1985-GR-XIII_1_2_3-p1
      *> rules: [1985-GR-XIII.1.2.3-p1]
      *> portable: unverified
      *>---
      *> §1985:XIII.1.2.3 p1 (LANGUAGE CONCEPTS). A refusal: the rule
      *> forbids line 43 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2197 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-17.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * REFUSAL twin of rw_ctr_ok_85.cob, one line changed:
      * LINE-COUNTER changed by the program: only the RWCS may change it (XIII.1.2.3).
      * CONTROL for the counter refusals (XIII.1.2.2-p1,
      * XIII.1.2.3-p1, SR-XIII.1.2.4-p1). TB is subscripted by a
      * working-storage item in a SOURCE clause; SC is a sum counter;
      * the procedure division reads LINE-COUNTER and writes
      * PAGE-COUNTER. Expected: T=B / LC 03 / PC 0007 / SC 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCTRX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rwctr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  TBV     PIC X(3) VALUE "ABC".
       01  TBR REDEFINES TBV.
           02  TB  PIC X OCCURS 3 TIMES.
       01  IX      PIC 9 VALUE 2.
       01  AMT     PIC 9 VALUE 5.
       01  W2      PIC 99.
       01  W4      PIC 9(4).
       01  W5      PIC 99.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE TB(IX).
       01  CF-1 TYPE CF FINAL LINE PLUS 1.
           02  SC COLUMN 1 PIC 99 SUM AMT.
           02  COLUMN 5 PIC X SOURCE TB(IX).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           DISPLAY "T=" TB(IX).
           GENERATE DE-1.
           MOVE LINE-COUNTER TO W2.
           DISPLAY "LC " W2.
           MOVE 7 TO LINE-COUNTER.
           MOVE PAGE-COUNTER TO W4.
           DISPLAY "PC " W4.
           MOVE SC TO W5.
           DISPLAY "SC " W5.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
      *>--- test
      *> id: pb5924-line-counter-range-85
      *> rules: [1985-GR-XIII.1.2.3-p1, 1985-GR-XIII.3.10.2-p5, 1985-GR-XIII.3.10.2-p7]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:XIII.1.2.3 (cite.py: OK): "representing a range of values from 0 through 999999"
      *> LINE-COUNTER is 0 after INITIATE and, with no PAGE clause, 1001
      *> details of LINE PLUS 999 carry it to 999999 without loss.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LNCTR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "lnctr85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  W6      PIC 9(6) VALUE 0.
       01  N       PIC 9(4) VALUE 0.
       01  W6-E PIC ZZZZZ9.
       REPORT SECTION.
       RD  R-1.
       01  DE-1 TYPE DETAIL LINE PLUS 999.
           03  COLUMN 1 PIC X(3) VALUE "DET".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           MOVE LINE-COUNTER TO W6.
           MOVE W6 TO W6-E
           DISPLAY "A " W6-E.
           GENERATE DE-1.
           MOVE LINE-COUNTER TO W6.
           MOVE W6 TO W6-E
           DISPLAY "B " W6-E.
           PERFORM GEN-P 1000 TIMES.
           MOVE LINE-COUNTER TO W6.
           MOVE W6 TO W6-E
           DISPLAY "C " W6-E.
           TERMINATE R-1.
           CLOSE PRT.
           EXIT PROGRAM.
       GEN-P.
           GENERATE DE-1.
       END PROGRAM LNCTR.
      *>--- test
      *> id: 1985-SR-XIII_1_2_4-p1
      *> rules: [1985-SR-XIII.1.2.4-p1]
      *> portable: unverified
      *>---
      *> §1985:XIII.1.2.4 p1 (LANGUAGE CONCEPTS). A refusal: the rule
      *> forbids line 31 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2751 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-17.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * REFUSAL twin of rw_ctr_ok_85.cob, one line changed:
      * LINE-COUNTER as a subscript in the Report Section (XIII.1.2.4).
      * CONTROL for the counter refusals (XIII.1.2.2-p1,
      * XIII.1.2.3-p1, SR-XIII.1.2.4-p1). TB is subscripted by a
      * working-storage item in a SOURCE clause; SC is a sum counter;
      * the procedure division reads LINE-COUNTER and writes
      * PAGE-COUNTER. Expected: T=B / LC 03 / PC 0007 / SC 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCTRX.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rwctr.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  TBV     PIC X(3) VALUE "ABC".
       01  TBR REDEFINES TBV.
           02  TB  PIC X OCCURS 3 TIMES.
       01  IX      PIC 9 VALUE 2.
       01  AMT     PIC 9 VALUE 5.
       01  W2      PIC 99.
       01  W4      PIC 9(4).
       01  W5      PIC 99.
       REPORT SECTION.
       RD  R-1 CONTROL IS FINAL
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X SOURCE TB(LINE-COUNTER).
       01  CF-1 TYPE CF FINAL LINE PLUS 1.
           02  SC COLUMN 1 PIC 99 SUM AMT.
           02  COLUMN 5 PIC X SOURCE TB(IX).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           DISPLAY "T=" TB(IX).
           GENERATE DE-1.
           MOVE LINE-COUNTER TO W2.
           DISPLAY "LC " W2.
           MOVE 7 TO PAGE-COUNTER.
           MOVE PAGE-COUNTER TO W4.
           DISPLAY "PC " W4.
           MOVE SC TO W5.
           DISPLAY "SC " W5.
           TERMINATE R-1.
           CLOSE PRT.
           STOP RUN.
