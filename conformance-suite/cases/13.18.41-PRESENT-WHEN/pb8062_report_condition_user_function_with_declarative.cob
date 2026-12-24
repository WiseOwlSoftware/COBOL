*>--- conformance-case
*> id: pb8062_report_condition_user_function_with_declarative
*> rules: [GR-13.18.41.4-2, 2014-GR-13.18.41.3-2, 2002-GR-13.16.39.3-2, GR-8.4.3.2.4-6, 2014-GR-8.4.2.2.3-6,
*>     2002-GR-8.4.2.2.3-5]
*> accept: {from: 2002}
*> requires: [A.4.11, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> "condition-1 of each PRESENT WHEN clause is evaluated before the processing of any LINE clauses for the
*> report group" (§2023:13.18.41.4 GR2, §2014:13.18.41.3 GR2, §2002:13.16.39.3 GR2). The condition may contain
*> a function-identifier, here FR, activated by the GENERATE statement; exception checking and a declarative
*> elsewhere in the program do not change that. A report clause's steps stand outside the procedure division's
*> dispatch method, whose frame the exception landing of an activation asked for: the compiler stopped with an
*> internal error (kb/Work PB8062).
>>TURN EC-BOUND-SUBSCRIPT CHECKING ON
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8062-FR.
DATA DIVISION.
LINKAGE SECTION.
01 A PIC 9(3).
01 R PIC 9(3).
PROCEDURE DIVISION USING A RETURNING R.
   DISPLAY "in FR" MOVE 3 TO R GOBACK.
END FUNCTION PB8062-FR.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8062-S01.
ENVIRONMENT DIVISION. CONFIGURATION SECTION. REPOSITORY. FUNCTION PB8062-FR.
INPUT-OUTPUT SECTION. FILE-CONTROL. SELECT F ASSIGN TO "rc05r".
DATA DIVISION.
FILE SECTION.
FD F REPORT IS R1.
WORKING-STORAGE SECTION.
01 T.
  02 E PIC 9(3) OCCURS 3 VALUE 1.
01 I PIC 9 VALUE 5.
REPORT SECTION.
RD R1 PAGE LIMIT 20 LINES.
01 D1 TYPE DE.
  02 LINE PLUS 1.
    03 COLUMN 1 PIC 9(3) PRESENT WHEN PB8062-FR(E(1)) = 3 SOURCE I.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
   USE AFTER EXCEPTION CONDITION EC-BOUND-SUBSCRIPT.
HP.
   DISPLAY "H" RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
   OPEN OUTPUT F INITIATE R1
   GENERATE D1
   DISPLAY "after gen"
   TERMINATE R1 CLOSE F STOP RUN.
