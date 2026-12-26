*>--- conformance-case
*> id: year_to_yyyy_two_arguments_window
*> rules: [RV-15.100.1-p1, 2014-RV-15.93-p1, 2002-RV-15.81-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:15.100.1 (§2014:15.93, §2002:15.81): "Argument-2, when added to the year at the time of execution, defines the ending year of a
*> 100-year interval, or sliding window, into which the year of argument-1 falls."
*> Argument-2 is 10 and argument-3 is omitted, so the interval ends with the year ten years after the current one. YA, the two last
*> digits of that year, is that year: 10 years ahead. YB, the digits of the year after it, falls out of the interval at its end and is
*> the first year of the interval: 100 years before the 11th year ahead, 89 years back.
*> A compiler that ignores argument-2 when argument-3 is omitted, and takes the window of 50 years, has 11 years ahead for YB.
IDENTIFICATION DIVISION.
PROGRAM-ID. P7EYY2.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CY PIC 9(4).
01 YA PIC 99.
01 YB PIC 99.
01 D PIC S9(5).
01 D-E PIC ---9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION CURRENT-DATE (1:4) TO CY
    COMPUTE YA = FUNCTION MOD (CY + 10, 100)
    COMPUTE YB = FUNCTION MOD (CY + 11, 100)
    COMPUTE D = FUNCTION YEAR-TO-YYYY (YA 10) - CY
    MOVE D TO D-E
    DISPLAY "LAST YEAR OF THE INTERVAL: " D-E
    COMPUTE D = FUNCTION YEAR-TO-YYYY (YB 10) - CY
    MOVE D TO D-E
    DISPLAY "FIRST YEAR OF THE INTERVAL: " D-E
    STOP RUN.
