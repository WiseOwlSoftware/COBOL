*>--- conformance-case
*> id: seconds_from_formatted_time_with_a_fraction
*> rules: [RV-15.79.1-p2, 2014-RV-15.74-p2, 2014-RV-15.6-T22.68]
*> accept: {from: 2014}
*> source-format: free
*>---
*> The type of SECONDS-FROM-FORMATTED-TIME is numeric (§2023:15.79.1):
*> the fraction of the second belongs to the value. An integer function
*> would return 61. Argument-1 and argument-2 may both be national.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFFTFRAC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 99.99.
01 NT PIC N(11) VALUE N"00:01:02.75".
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = FUNCTION SECONDS-FROM-FORMATTED-TIME(
        "hh:mm:ss.ss" "00:01:01.50")
    DISPLAY E
    COMPUTE E = FUNCTION SECONDS-FROM-FORMATTED-TIME(
        N"hh:mm:ss.ss" NT)
    DISPLAY E
    STOP RUN.
