      *>--- conformance-case
      *> id: 2014-SR-13_18_63_2-29-2
      *> rules: [SR-13.18.63.3-35, 2014-SR-13.18.63.2-29,
      *>    2002-SR-13.16.61.2-26]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-13_18_63_2-29-2-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2014:13.18.63.2 SR29 (§2002:13.16.61.2 SR26, §2023:13.18.63.3
      *> SR35): "The number of operands of the VALUE clause shall be
      *> equal to the number of repetitions of the repeating entry or
      *> the same number multiplied by the number of repetitions of any
      *> number of successive repeating entries at higher levels than
      *> the repeating entry."
      *> The entry has three repetitions, on two lines: 3 and 6
      *> operands are allowed, and it has four. A compiler that refuses
      *> too few operands only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D4329B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "D4329B.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD PRT REPORT IS R1.
       REPORT SECTION.
       RD R1.
       01 DT TYPE DE.
        02 LINE PLUS 1 OCCURS 2 TIMES.
<<       03 COLUMN 1 PIC X OCCURS 3 STEP 2 VALUES "A" "B" "C" "D".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT PRT
           INITIATE R1
           GENERATE DT
           TERMINATE R1
           CLOSE PRT
           DISPLAY "DONE"
           STOP RUN.
