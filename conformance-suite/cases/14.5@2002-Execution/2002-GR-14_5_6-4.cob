*>--- conformance-case
*> id: 2002-GR-14_5_6-4
*> rules: [2002-GR-14.5.6-4, 2002-GR-8.1.4-p3, 2002-GR-8.2-T1.1, 2002-GR-8.2-p3, 2014-GR-14.6.6-4, GR-14.6.6-4,
*>    2014-GR-8.1.4-p3, GR-8.1.5-p3, 2014-GR-8.2-T1.1, GR-8.2.1-T1.1, 2014-GR-8.2-p3, GR-8.2.1-p3]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.5.6 GR4: "If an alphabet-name specified in the PROGRAM COLLATING SEQUENCE clause of the OBJECT-COMPUTER
*> paragraph is associated with a locale, category LC_COLLATE in the associated locale is used for comparisons and
*> ordering as specified in 12.2.5, OBJECT-COMPUTER paragraph." §2002:8.1.4 p3: "When a locale is specified, the
*> associated ordering is determined at runtime." §2002:8.2 Table 1 row 1: "LC_COLLATE | Collating sequence". §2002:8.2
*> p3: "When the use of cultural elements from a locale is specified for a source unit, the specific values, formats, or
*> algorithms associated with the locale categories are determined at runtime." The order of a locale is not portable.
*> But the comparisons of this program and the function LOCALE-COMPARE both use category LC_COLLATE of the current
*> locale (§2002:14.5.6 GR7), so they agree for every pair of operands, whatever the locale is. The program counts the
*> pairs for which they do not, at activation, after LC_COLLATE is set to the system default locale and after LC_ALL is
*> set to the user default one.
*> A compiler that compares in the native sequence displays a number other than 0 where the locale has another order.
*> One that fixes the order at compile time, or takes it from another category, does so after a SET statement that
*> changes the locale.
*> The later texts have the same rule: §2014:14.6.6 GR4, §2023:14.6.6 GR4, §2014:8.1.4 p3, §2023:8.1.5 p3, §2014:8.2
*> Table 1 row 1, §2023:8.2.1 Table 1 row 1, §2014:8.2 p3, §2023:8.2.1 p3.
IDENTIFICATION DIVISION.
PROGRAM-ID. COLLAGR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
OBJECT-COMPUTER. SUITE-COMPUTER PROGRAM COLLATING SEQUENCE IS LOC.
SPECIAL-NAMES.
    ALPHABET LOC IS LOCALE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PAIRS VALUE "a B A b abAB-abaa bab10 9 9 10".
   05 P OCCURS 8 TIMES.
      10 X PIC XX.
      10 Y PIC XX.
01 I PIC 99.
01 R PIC X.
01 C PIC X.
01 BAD PIC 99 VALUE 0.
01 BE PIC Z9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "a B A b abAB-abaaba 10 99 10A  A" TO PAIRS
    PERFORM CHECK-ALL
    DISPLAY "AT ACTIVATION   " BE
    SET LOCALE LC_COLLATE TO SYSTEM-DEFAULT
    PERFORM CHECK-ALL
    DISPLAY "SYSTEM DEFAULT  " BE
    SET LOCALE LC_ALL TO USER-DEFAULT
    PERFORM CHECK-ALL
    DISPLAY "USER DEFAULT    " BE
    STOP RUN.
CHECK-ALL.
    MOVE 0 TO BAD
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 8
        EVALUATE TRUE
            WHEN X (I) < Y (I) MOVE "<" TO R
            WHEN X (I) > Y (I) MOVE ">" TO R
            WHEN OTHER MOVE "=" TO R
        END-EVALUATE
        MOVE FUNCTION LOCALE-COMPARE (X (I) Y (I)) TO C
        IF R = C CONTINUE ELSE ADD 1 TO BAD END-IF
    END-PERFORM
    MOVE BAD TO BE.
