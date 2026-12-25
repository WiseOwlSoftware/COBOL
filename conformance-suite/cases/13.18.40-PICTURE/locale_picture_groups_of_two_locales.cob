*>--- conformance-case
*> id: locale_picture_groups_of_two_locales
*> rules: [2002-GR-13.16.38.4-12, 2014-GR-13.18.40.4-12, GR-13.18.40.5-12]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*>---
*> §2023:13.18.40.5 GR12: "The decimal separator, the grouping separator,
*> and the number of digits in a group are determined from the locale
*> category LC_MONETARY." The rule is §2014:13.18.40.4 GR12 and
*> §2002:13.16.38.4 GR12.
*> The two locales put another number of digits before the first separator
*> of 1234567 (the promise of the adapter). NUMVAL-C takes grouping
*> separators in accordance with the grouping of its locale (§2023:15.68.3
*> AR5b.6). A compiler that groups by threes for every locale prints ONE
*> GROUPING.
IDENTIFICATION DIVISION.
PROGRAM-ID. LOCGRP2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    LOCALE L1 IS SUITE-LOCALE
    LOCALE L2 IS SUITE-OTHER-LC-MONETARY-GROUP.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  A1 PIC 9(7) LOCALE IS L1 SIZE IS 20 USAGE NATIONAL.
01  A2 PIC 9(7) LOCALE IS L2 SIZE IS 20 USAGE NATIONAL.
01  X  PIC N(20).
01  I  PIC 99.
01  K  PIC 99.
01  K1 PIC 99.
PROCEDURE DIVISION.
MAIN-P.
    MOVE 1234567 TO A1 A2
    MOVE A1 TO X
    PERFORM COUNT-P
    MOVE K TO K1
    IF FUNCTION TEST-NUMVAL-C (X LOCALE L1) = 0 DISPLAY "L1 TAKES IT" ELSE DISPLAY "L1 REFUSES IT" END-IF
    IF FUNCTION NUMVAL-C (X LOCALE L1) = 1234567 DISPLAY "READ BACK" ELSE DISPLAY "ANOTHER VALUE" END-IF
    MOVE A2 TO X
    PERFORM COUNT-P
    IF FUNCTION TEST-NUMVAL-C (X LOCALE L2) = 0 DISPLAY "L2 TAKES IT" ELSE DISPLAY "L2 REFUSES IT" END-IF
    IF FUNCTION NUMVAL-C (X LOCALE L2) = 1234567 DISPLAY "READ BACK" ELSE DISPLAY "ANOTHER VALUE" END-IF
    IF K1 = K DISPLAY "ONE GROUPING" ELSE DISPLAY "TWO GROUPINGS" END-IF
    STOP RUN.
COUNT-P.
    MOVE 0 TO K
    PERFORM VARYING I FROM 1 BY 1 UNTIL I = 20 OR K > 0 AND X (I:1) NOT NUMERIC
        IF X (I:1) IS NUMERIC ADD 1 TO K END-IF
    END-PERFORM.
