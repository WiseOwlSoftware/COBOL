*>--- conformance-case
*> id: formatted_date_and_time_arguments_control
*> rules: [2014-SR-8.4.2.2.2-8, SR-8.4.3.2.3-8, AR-15.41.3-5,
*>    2014-AR-15.37.2-5, AR-15.40.3-6, 2014-AR-15.36.2-6, AR-15.48.3-3,
*>    2014-AR-15.44.2-3]
*> accept: {from: 2014}
*> source-format: free
*>---
*> §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax rule: "Specific
*> rules governing the number, class, category, and type of argument-1 are
*> given for intrinsic functions in the definition of that intrinsic
*> function".
*> The offset from UTC is given with an offset format and with a UTC format,
*> and the date is an item of the class of the format. Day 143951 is
*> 1995-02-15, 45296 seconds are 12:34:56, and UTC is an hour earlier.
*> Fails if a legal argument is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. FMTARG14.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X(8) VALUE "19950215".
01 ND PIC N(8) VALUE N"19950215".
01 T PIC X(20).
01 E PIC Z(7)9.
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION FORMATTED-TIME("hhmmss+hhmm" 45296 60) TO T
    DISPLAY T
    MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" 143951 45296 60) TO T
    DISPLAY T
    COMPUTE E = FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D)
    DISPLAY E
    STOP RUN.
