*>--- conformance-case
*> id: l1_repository_bare_intrinsic_names
*> rules: [2014-GR-12.3.7.3-14, 2014-GR-12.3.7.3-13,
*>    GR-12.3.8.4-13, FMT-15.46.2, FMT-15.48.2]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2014:12.3.7.3 GR14: "If ALL is specified in the intrinsic format of
*> the function-specifier, it is as if each of the
*> intrinsic-function-names defined in 8.11, Intrinsic function names,
*> were specified." GR13 (§2023:12.3.8.4 GR13): such a name "may be
*> specified as a function-identifier without being preceded by the
*> keyword FUNCTION". INTEGER-OF-DATE is a name of every list since
*> 2002; TRIM and INTEGER-OF-FORMATTED-DATE are new in the list of 2014.
*> Each is written without the word, and the two date functions with it
*> too.
*> The integer date form of a date is the number of days after December
*> 31, 1600 (§2023:15.5.2). The year 1601 has 365 days, so February 15,
*> 1602 has 365 + 31 + 15 = 411.
*> Fails if ALL specifies the names of the 2002 list alone, or if the
*> word FUNCTION is asked for (an undefined name).
IDENTIFICATION DIVISION.
PROGRAM-ID. L1REPOBARE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY. FUNCTION ALL INTRINSIC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A8 PIC X(8) VALUE "16020215".
01 T5 PIC X(5) VALUE "  AB ".
01 X4 PIC X(4).
01 R-E PIC ZZZ9.
PROCEDURE DIVISION.
MAIN.
    COMPUTE R-E = INTEGER-OF-DATE (16020215)
    DISPLAY "INTEGER-OF-DATE " R-E
    COMPUTE R-E = FUNCTION INTEGER-OF-DATE (16020215)
    DISPLAY "THE SAME WITH FUNCTION " R-E
    COMPUTE R-E = INTEGER-OF-FORMATTED-DATE ("YYYYMMDD" A8)
    DISPLAY "INTEGER-OF-FORMATTED-DATE " R-E
    COMPUTE R-E = FUNCTION INTEGER-OF-FORMATTED-DATE ("YYYYMMDD" A8)
    DISPLAY "THE SAME WITH FUNCTION " R-E
    MOVE TRIM (T5) TO X4
    DISPLAY "TRIM [" X4 "]"
    STOP RUN.
END PROGRAM L1REPOBARE.
