*>--- conformance-case
*> id: 2002-GR-8_2-T1_6
*> rules: [2002-GR-8.2-T1.6, 2014-GR-8.2-T1.6, GR-8.2.1-T1.6]
*> accept: {from: 2002}
*> requires: [A.4.9]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.2 Table 1 row 6: "LC_TIME | Date and time formats". The characters of a locale's date and time are not
*> portable. But they belong to LC_TIME alone, so LOCALE-DATE and LOCALE-TIME return the same characters after a SET
*> statement that sets the five other categories to the system default locale, and after one that sets LC_TIME to the
*> user default locale, which it already was.
*> A compiler that takes the formats from another category, or keeps one locale for all of them, displays FORMAT CHANGED
*> where the user default and the system default locale differ.
*> The later texts have the same rule: §2014:8.2 Table 1 row 6, §2023:8.2.1 Table 1 row 6.
IDENTIFICATION DIVISION.
PROGRAM-ID. LCTIME2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D1 PIC X(60).
01 D2 PIC X(60).
01 T1 PIC X(60).
01 T2 PIC X(60).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION LOCALE-DATE ("20240315") TO D1
    MOVE FUNCTION LOCALE-TIME ("134509") TO T1
    SET LOCALE LC_COLLATE LC_CTYPE LC_MONETARY LC_NUMERIC LC_MESSAGES TO SYSTEM-DEFAULT
    PERFORM COMPARE-THEM
    SET LOCALE LC_TIME TO USER-DEFAULT
    PERFORM COMPARE-THEM
    STOP RUN.
COMPARE-THEM.
    MOVE FUNCTION LOCALE-DATE ("20240315") TO D2
    MOVE FUNCTION LOCALE-TIME ("134509") TO T2
    IF D1 = D2 AND T1 = T2
        DISPLAY "SAME FORMAT"
    ELSE
        DISPLAY "FORMAT CHANGED"
    END-IF.
