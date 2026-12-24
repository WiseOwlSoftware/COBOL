      *>--- conformance-case
      *> id: 1985-GR-XIII_3_10_2-p2
      *> rules: [1985-GR-XIII.3.10.2-p2, 1985-GR-XIII.3.10.3-1, 1985-GR-XIII.3.10.3-2, 1985-GR-XIII.3.10.3-3, 1985-GR-XIII.3.10.3-p2]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.3.10.2 p2; §1985:XIII.3.10.3 GR1; §1985:XIII.3.10.3
      *> GR2; §1985:XIII.3.10.3 GR3; §1985:XIII.3.10.3 p2 (PRESENTATION
      *> RULES TABLES). An output test: the program must translate and
      *> run at 85 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> PB5453 reader of lineage-reads-1985/s-17.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> XIII.3.10.3 (1)-(3), XIII.3.10.2-p2: LINE NUMBER sequences
      *> 'A R' (RH), 'R' (DE) and 'NP R' (RF) are permissible.
      *> What the test reads is LINE-COUNTER and PAGE-COUNTER, not the
      *> report file: how the file holds a page advance and the lines
      *> between two print lines is the implementor's (XIII.3.2.4 GR2).
      *>   The report heading takes lines 2 and 3 of page 1.
      *>   After GENERATE: page 1, line 6. The first body group with a
      *>   relative LINE goes to the FIRST DETAIL line.
      *>   After TERMINATE: page 2, line 5. NEXT PAGE puts RF on a page
      *>   of its own from line 4 (RF rule 3c), RF2 is one line below
      *>   (rule 4a), and a page advance adds 1 to PAGE-COUNTER
      *>   (XIII.3.5.5 rule 5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSEQ.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rwseq.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       WORKING-STORAGE SECTION.
       01  PG-E PIC Z9.
       01  LN-E PIC Z9.
       REPORT SECTION.
       RD  R-1 PAGE LIMIT 30 LINES HEADING 1 FIRST DETAIL 6
           LAST DETAIL 20 FOOTING 25.
       01  RH-1 TYPE RH.
           02  LINE 2.
               03  COLUMN 1 PIC X(3) VALUE "RH1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "RH2".
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(3) VALUE "DE1".
       01  RF-1 TYPE RF.
           02  LINE 4 ON NEXT PAGE.
               03  COLUMN 1 PIC X(3) VALUE "RF1".
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "RF2".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           MOVE PAGE-COUNTER TO PG-E.
           MOVE LINE-COUNTER TO LN-E.
           DISPLAY "AFTER DE P" PG-E " L" LN-E.
           TERMINATE R-1.
           MOVE PAGE-COUNTER TO PG-E.
           MOVE LINE-COUNTER TO LN-E.
           DISPLAY "AFTER RF P" PG-E " L" LN-E.
           CLOSE PRT.
           STOP RUN.
