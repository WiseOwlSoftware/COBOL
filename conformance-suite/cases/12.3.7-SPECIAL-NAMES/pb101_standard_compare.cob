*>--- conformance-case
*> id: pb101_standard_compare
*> rules: [SR-12.3.7.3-9, GR-12.3.7.4-17, AR-15.3-12, AR-15.85.3-1, AR-15.85.3-2, AR-15.85.3-3,
*>    AR-15.85.3-5, AR-15.85.3-6, RV-15.85.4-1, RV-15.85.4-3, RV-15.85.4-4, RV-15.85.4-5,
*>    RV-15.85.4-6, RV-15.85.4-7, FMT-15.85.2, DOC-A.1-42, 2002-SR-12.2.6.2-9, 2002-AR-15.2-11,
*>    2002-FMT-15.69.1, 2002-AR-15.69.2-3, 2002-RV-15.69.3-1, 2002-RV-15.69.3-4, 2002-RV-15.69.3-6,
*>    2002-RV-15.69.3-7, 2014-AR-15.79.2-5,
*>    2014-RV-15.79.3-5, 2014-RV-15.6-T22.73, 2014-GR-A.3-19,
*>    2014-DOC-A.4.8-11, 2014-DOC-A.1-39, 2014-AR-15.3-11,
*>    2014-RV-15.79.3-1, 2014-RV-15.79.3-6, 2014-RV-15.79.3-7,
*>    2014-RV-15.79.3-4, 2014-FMT-15.79.1]
*> accept: [2002, 2014]
*> requires: [2002-B.3-8, 2014-A.3-19, 2014-A.4.8]
*> source-format: free
*>---
      *> ISO 15.85 STANDARD-COMPARE and the SPECIAL-NAMES ORDER TABLE clause (12.3.7.2; kb/Work PB101).
      *> The general format (15.85.2) is
      *>     FUNCTION STANDARD-COMPARE ( argument-1 argument-2 [ ordering-name-1 ] [ argument-4 ] )
      *> Without ordering-name-1 "the default ordering table 'ISO14651_2010_TABLE1' ... shall be used" (2014
      *> 15.79.2 AR5; 2002 15.69.2 AR4 names that of its own edition of ISO/IEC 14651), so the lines that show an
      *> order read the default table. Which literals the ORDER TABLE clause accepts, and so what table OT1 is, is
      *> the implementor's (12.3.7.4 GR17): with OT1 the program compares values that are equal in every table.
      *>
      *> What each line proves:
      *>   L1/L2/L3  — 15.85.4 r5's "ordering level being used": level 1 is base letters (case and accents
      *>               invisible), level 2 adds accents, level 3 adds case (CLDR root: lowercase first).
      *>   L3HY/L4HY — the ISO/IEC 14651 default treatment of punctuation: variable characters are ignored
      *>               through level 3 and weighted at level 4, so "a-b" = "ab" at 3 and "a-b" < "ab" at 4.
      *>   OMHY      — 15.85.4 r1: "If argument-4 is unspecified, the highest level defined in the ordering
      *>               table is used" — it must equal the level-4 answer, not the level-3 one.
      *>   RES       — 15.85.4's NOTE: "not necessarily a character-by-character comparison and not
      *>               necessarily a case-sensitive comparison". Ordinally 'R' (x52) < 'r' (x72), so a
      *>               code-unit comparison would answer ">" where the cultural ordering answers "<".
      *>   TRAIL/SPC — 15.85.4 r4: trailing spaces truncated, an all-space operand truncated to ONE space.
      *>   LEN       — 15.85.4 r7: "The length of the returned value is 1."
      *> Non-ASCII appears only inside literals (UTF-8 source); every DISPLAY is ASCII.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB101SCMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ORDER TABLE OT1 IS SUITE-ORDER-TABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-ACC  PIC X   VALUE "á".
       01 R-ACC  PIC X(6) VALUE "Résumé".
       01 LEN-R  PIC 9.
       01  LEN-R-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
      *> Level 1 — base letters only (15.85.4 r5).
           DISPLAY "L1AA=" FUNCTION STANDARD-COMPARE("a" "A" 1).
           DISPLAY "L1AC=" FUNCTION STANDARD-COMPARE("a" A-ACC 1).
      *> Level 2 — accents count, case does not.
           DISPLAY "L2AA=" FUNCTION STANDARD-COMPARE("a" "A" 2).
           DISPLAY "L2AC=" FUNCTION STANDARD-COMPARE("a" A-ACC 2).
      *> Level 3 — case counts.
           DISPLAY "L3AA=" FUNCTION STANDARD-COMPARE("a" "A" 3).
      *> Levels 3 and 4 over a variable (punctuation) character.
           DISPLAY "L3HY=" FUNCTION STANDARD-COMPARE("a-b" "ab" 3).
           DISPLAY "L4HY=" FUNCTION STANDARD-COMPARE("a-b" "ab" 4).
      *> argument-4 omitted = the highest level defined (15.85.4 r1).
           DISPLAY "OMHY=" FUNCTION STANDARD-COMPARE("a-b" "ab").
      *> The three returned values (15.85.4 r6).
           DISPLAY "EQ=" FUNCTION STANDARD-COMPARE("abc" "abc" OT1).
           DISPLAY "GT=" FUNCTION STANDARD-COMPARE("b" "a").
           DISPLAY "RES=" FUNCTION STANDARD-COMPARE("resume" R-ACC).
      *> The r4 operand rule.
           DISPLAY "TRAIL=" FUNCTION STANDARD-COMPARE("abc" "abc   " OT1).
           DISPLAY "SPCS=" FUNCTION STANDARD-COMPARE("    " " " OT1).
      *> r7 — the returned value is one character position long.
           MOVE FUNCTION LENGTH(FUNCTION STANDARD-COMPARE("a" "b" OT1)) TO LEN-R.
           MOVE LEN-R TO LEN-R-E
           DISPLAY "LEN=" LEN-R-E.
      *> Each form of the format with the ordering-name: equal values are equal at the highest level and at level 1.
           DISPLAY "NAMED=" FUNCTION STANDARD-COMPARE("a" "a" OT1)
               FUNCTION STANDARD-COMPARE("a" "a" OT1 1).
           STOP RUN.
