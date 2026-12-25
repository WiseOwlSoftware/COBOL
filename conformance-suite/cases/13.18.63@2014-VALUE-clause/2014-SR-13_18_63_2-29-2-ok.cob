      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-29-2-ok
      *> rules: [SR-13.18.63.3-35, 2014-SR-13.18.63.2-29,
      *>    2002-SR-13.16.61.2-26]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-13_18_63_2-29-2: three operands for
      *> three repetitions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VP6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "A10VP6.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DT TYPE DE.
        02 LINE PLUS 1 OCCURS 2 TIMES.
         03 COLUMN 1 PIC X OCCURS 3 STEP 2 VALUES "A" "B" "C".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
