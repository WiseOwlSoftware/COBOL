*>--- conformance-case
*> id: formatted-datetime-with-an-alphanumeric-time
*> rules: [2014-AR-15.36.2-4, AR-15.40.3-4]
*> flag: {kind: syntax, at: {from: 2014},
*>    why: "The argument rule states the number, class, category or
*>    type of an argument, and SR8 of the function-identifier sends
*>    to it"}
*> control: formatted_date_and_time_arguments_control
*> source-format: free
*>---
*> §2014:8.4.2.2.2 SR8 and §2023:8.4.3.2.3 SR8, a syntax rule: "Specific
*> rules governing the number, class, category, and type of argument-1 are
*> given for intrinsic functions in the definition of that intrinsic
*> function".
*> §2014:15.36.2 AR4 and §2023:15.40.3 AR4: "Argument-3 shall be a value in
*> standard numeric time form", which is numeric. "45296" is alphanumeric.
*> Fails if its digits are taken for a number of seconds.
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
    MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmssZ" 143951 "45296" 60) TO T *> <<
    DISPLAY T
    COMPUTE E = FUNCTION INTEGER-OF-FORMATTED-DATE("YYYYMMDD" D)
    DISPLAY E
    STOP RUN.
