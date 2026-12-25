*>--- conformance-case
*> id: pb1222-multiple-column-not-increasing
*> rules: [SR-13.18.14.3-10, 2014-SR-13.18.14.2-10,
*>    2002-SR-13.16.14.2-10]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb1222-multiple-column-not-increasing-ok
*> requires: [A.4.11]
*> source-format: free
*>---
      *> §2023:13.18.14.3 SR10: "If more than one integer-1 or integer-2
      *> operand is specified the clause is referred to as a multiple
      *> COLUMN clause and the following additional rules apply: a) No
      *> OCCURS clause shall be specified in the same entry. b) All the
      *> occurrences of integer-1 shall be in increasing order of
      *> magnitude." (§2002:13.16.14.2 SR10 and §2014:13.18.14.2 SR10 say
      *> the same.)
      *> This leg (b): the third operand of integer-1 is less than the second. Operands out of
      *> order also break the rule that absolute items of a line ascend; no
      *> program can break one without the other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W11EPB1222MULTIPLECOLUMN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT ASSIGN TO "W11EPB1222MULTIPLECOLUMN.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD  RPT REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WA PIC X VALUE "A".
       01  WB PIC X VALUE "B".
       01  WN PIC 9 VALUE 1.
       01  WS-ON PIC 9 VALUE 1.
       REPORT SECTION.
       RD  R1 PAGE LIMIT IS 20 LINES.
       01  D1 TYPE DE LINE PLUS 1.
           03  COLUMN 5 20 10 PIC X VALUE "A". *> <<
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPT.
           DISPLAY "DONE".
           STOP RUN.
