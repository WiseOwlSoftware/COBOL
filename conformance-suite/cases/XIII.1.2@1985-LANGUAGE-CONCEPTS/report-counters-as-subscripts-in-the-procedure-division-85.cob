      *>--- conformance-case
      *> id: report-counters-as-subscripts-in-the-procedure-division-85
      *> rules: [1985-SR-XIII.1.2.4-p1, 1985-GR-XIII.1.2.2-p1]
      *> accept: [85]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §1985:XIII.1.2.4: "In the Report Section, neither a sum
      *> counter nor the special registers LINE-COUNTER and
      *> PAGE-COUNTER can be used as a subscript." In the Procedure
      *> Division they can: PAGE-COUNTER "may be used in any context in
      *> which a data item with an integer value can appear"
      *> (§1985:XIII.3.5.5 rule 2; rule 2 of §1985:XIII.3.5.6 says the
      *> same of LINE-COUNTER).
      *> INITIATE sets PAGE-COUNTER to 1, the letter A. The first
      *> detail group is on line 3, FIRST DETAIL, the letter C, and
      *> adds 2 to the sum counter SC, the letter B.
      *> §1985:XIII.1.2.2: the description of PAGE-COUNTER is "that of
      *> an unsigned integer", so a MOVE of -4 to it stores 4, the
      *> letter D (§1985:VI.6.19.4 GR4b: "the absolute value of the
      *> sending operand is moved").
      *> Fails if a counter is refused as a subscript everywhere, or
      *> if PAGE-COUNTER is a signed item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "lcsub85.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-LETTERS PIC X(5) VALUE "ABCDE".
       01  WS-TABLE REDEFINES WS-LETTERS.
           02  TB     PIC X OCCURS 5.
       01  WS-AMT     PIC 9 VALUE 2.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL
           PAGE LIMIT 20 LINES HEADING 1 FIRST DETAIL 3
           LAST DETAIL 15 FOOTING 18.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       01  TYPE CF FINAL LINE PLUS 1.
           02  SC COLUMN 1 PIC 99 SUM WS-AMT.
       PROCEDURE DIVISION.
       P-1.
           OPEN OUTPUT PRT.
           INITIATE R1.
           GENERATE DE-1.
           DISPLAY "PAGE " TB (PAGE-COUNTER).
           DISPLAY "LINE " TB (LINE-COUNTER).
           DISPLAY "SUM " TB (SC).
           MOVE 5 TO PAGE-COUNTER.
           DISPLAY "PAGE " TB (PAGE-COUNTER).
           MOVE -4 TO PAGE-COUNTER.
           DISPLAY "UNSIGNED " TB (PAGE-COUNTER).
           TERMINATE R1.
           CLOSE PRT.
           STOP RUN.
