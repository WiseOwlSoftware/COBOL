*>--- conformance-case
*> id: substitute
*> rules: [AR-15.87.3-1, RV-15.87.4-2, RV-15.87.4-3, RV-15.87.4-4,
*>    RV-15.87.4-5, FMT-15.87.2, RV-15.6-T21.81, RV-15.87.1-T1.2]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> ISO §2023:15.87 SUBSTITUTE — argument-1 with each occurrence of argument-2 replaced by argument-3. Default is
      *> ALL occurrences; FIRST (rule 3.a) / LAST (rule 3.b) restrict to one; ANYCASE (rule 5) folds case; multiple
      *> argument-2/argument-3 pairs apply in one left-to-right pass (rules 3/4). S1 = "ABABAB", S2 = "CAT DOG".
      *> Without ANYCASE the lowercase "a" matches no "A" (CASE). ANYCASE, FIRST and LAST stand before each pair and hold
      *> With no match nothing is replaced (NONE). ANYCASE, FIRST and LAST hold
      *> for their pair alone: PAIR-1 has FIRST before the first of two, the others a keyword before the second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRSUBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S1   PIC X(6)  VALUE "ABABAB".
       01 WS-S2   PIC X(7)  VALUE "CAT DOG".
       01 WS-CASE PIC X(4)  VALUE "aAaA".
       01 WS-R    PIC X(12).
       01 WS-N    PIC N(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION SUBSTITUTE(WS-S1 "A" "X") TO WS-R.
           DISPLAY "ALL=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 FIRST "A" "X") TO WS-R.
           DISPLAY "FIRST=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 LAST "A" "X") TO WS-R.
           DISPLAY "LAST=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-CASE ANYCASE "a" "-") TO WS-R.
           DISPLAY "ANY=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S2 "CAT" "FISH" "DOG" "BIRD") TO WS-R.
           DISPLAY "MULTI=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 "AB" "WXYZ") TO WS-R.
           DISPLAY "GROW=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-CASE "a" "-") TO WS-R.
           DISPLAY "CASE=" WS-R.
           MOVE FUNCTION SUBSTITUTE(WS-S1 "C" "X") TO WS-R.
           DISPLAY "NONE=" WS-R.
           MOVE FUNCTION SUBSTITUTE("AABB" FIRST "A" "x" "B" "y") TO WS-R.
           DISPLAY "PAIR-1 FIRST=" WS-R.
           MOVE FUNCTION SUBSTITUTE("AABB" "A" "x" FIRST "B" "y") TO WS-R.
           DISPLAY "PAIR-2 FIRST=" WS-R.
           MOVE FUNCTION SUBSTITUTE("AABB" "A" "x" LAST "B" "y") TO WS-R.
           DISPLAY "PAIR-2 LAST=" WS-R.
           MOVE FUNCTION SUBSTITUTE("aAbB" "a" "x" ANYCASE "b" "y") TO WS-R.
           DISPLAY "PAIR-2 ANY=" WS-R.
      *> NATIONAL: ANYCASE (rule 5) with arguments of class national.
           MOVE FUNCTION SUBSTITUTE(N"aAbA" ANYCASE N"a" N"-") TO WS-N.
           IF WS-N = N"--b-" DISPLAY "NATIONAL=OK" ELSE DISPLAY "NATIONAL=WRONG".
           STOP RUN.
       END PROGRAM INTRSUBS.
