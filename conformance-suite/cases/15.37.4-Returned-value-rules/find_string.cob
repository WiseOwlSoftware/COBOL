*>--- conformance-case
*> id: find_string
*> rules: [RV-15.37.4-1, RV-15.37.4-2, RV-15.37.4-3, RV-15.37.4-4]
*> accept: {from: 2023}
*> source-format: free
*>---
      *> ISO §2023:15.37 FIND-STRING — the 1-based position of argument-2 within argument-1. Default: the FIRST
      *> occurrence; LAST (rule 1) the last; [START AFTER] argument-3 (rule 2) ignores that many matches first;
      *> ANYCASE (rule 4) folds case. No match / zero-length argument returns 0 (rules 3, 5). HAY = "ABCABCABC"
      *> has "ABC" at non-overlapping positions 1, 4, 7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTRFIND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-HAY  PIC X(9)  VALUE "ABCABCABC".
       01 WS-NDL  PIC X(3)  VALUE "ABC".
       01 WS-TXT  PIC X(11) VALUE "Hello World".
       01 WS-P    PIC 9.
       01 WS-BIG  PIC 9(19) VALUE 9999999999999999999.
01  WS-P-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "FIRST=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL LAST) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "LAST=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER 1) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "SKIP1=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL LAST START AFTER 1) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "LASTSKIP1=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-TXT "WORLD" ANYCASE) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "ANYCASE=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-TXT "WORLD") TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "CASED=" WS-P-E.
      *> NATIONAL: ANYCASE (rule 4) with arguments of class national.
           MOVE FUNCTION FIND-STRING(N"Hello World" N"WORLD" ANYCASE)
               TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "NATIONAL=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-HAY "ZZZ") TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "NONE=" WS-P-E.
      *> ARGUMENT-3 IS TOTAL (kb/Work PB254). ISO §2023:15.37.3 AR3 is the whole argument rule —
      *> "argument-3 shall be an integer data item or integer literal" — and places NO
      *> constraint on the value, while §2023:15.37.4 RV2/r3 answer for every integer: ignore that
      *> many matches, and if none is left return zero. So a value beyond the long the body
      *> once took is CONFORMING source and must reach rule 2 intact.
      *> EXHAUST3 — the in-range boundary: HAY has matches at 1, 4 and 7, so ignoring 3 of
      *> them leaves none and rule 3 answers 0.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER 3)
               TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "EXHAUST3=" WS-P-E.
      *> WIDESKIP / WIDELASTSKIP — a 19-digit LITERAL and a 19-digit DATA ITEM, both above
      *> 9 223 372 036 854 775 807. Rule 2 ignores every match, rule 3 returns 0. Before
      *> PB254 the §2023:15.3 narrowing landing substituted its checking-off default 0 for the
      *> ARGUMENT — "ignore no matches" — and the function answered 1, and 7 under LAST.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL START AFTER
               9999999999999999999) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "WIDESKIP=" WS-P-E.
           MOVE FUNCTION FIND-STRING(WS-HAY WS-NDL LAST START AFTER
               WS-BIG) TO WS-P.
           MOVE WS-P TO WS-P-E
           DISPLAY "WIDELASTSKIP=" WS-P-E.
           STOP RUN.
       END PROGRAM INTRFIND.
