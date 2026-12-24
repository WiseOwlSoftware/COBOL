*>--- conformance-case
*> id: pb8063_present_when_condition_evaluated_once
*> rules: [GR-13.18.41.4-2, 2014-GR-13.18.41.3-2, 2002-GR-13.16.39.3-2]
*> accept: {from: 2002}
*> requires: [A.4.11]
*> source-format: free
*> portable: unverified
*>---
*> "condition-1 of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for the
*> report group" (§2023:13.18.41.4 GR2, §2014:13.18.41.3 GR2, §2002:13.16.39.3 GR2): one evaluation of each
*> clause for one presentation. PB8063FR counts its activations. The entry with the clause has two subordinate
*> items and one item printed in three columns, and none of them evaluates the clause again (kb/Work PB8063).
*> Both conditions are true: FR gives 1, then 2, each less than 9.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8063FR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K PIC 9(3) VALUE 0.
LINKAGE SECTION.
01 R PIC 9(3).
PROCEDURE DIVISION RETURNING R.
   ADD 1 TO K DISPLAY "FR " K MOVE K TO R GOBACK.
END FUNCTION PB8063FR.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8063P.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. FUNCTION PB8063FR.
INPUT-OUTPUT SECTION. FILE-CONTROL. SELECT PRT ASSIGN TO "pb8063.txt".
DATA DIVISION.
FILE SECTION.
FD PRT REPORT IS RR.
WORKING-STORAGE SECTION.
01 A PIC X VALUE "a".
REPORT SECTION.
RD RR.
01 D TYPE DETAIL.
   02 LINE PLUS 1 PRESENT WHEN FUNCTION PB8063FR < 9.
      03 COLUMN 1 PIC X SOURCE A.
      03 COLUMN 3 PIC X SOURCE A.
   02 LINE PLUS 1.
      03 COLUMN 1 5 9 PIC X SOURCE A PRESENT WHEN FUNCTION PB8063FR < 9.
PROCEDURE DIVISION.
MP.
   OPEN OUTPUT PRT INITIATE RR
   DISPLAY "generate" GENERATE D
   DISPLAY "terminate" TERMINATE RR CLOSE PRT STOP RUN.
END PROGRAM PB8063P.
