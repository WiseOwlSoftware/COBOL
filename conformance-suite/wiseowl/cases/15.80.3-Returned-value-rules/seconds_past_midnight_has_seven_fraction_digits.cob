*>--- conformance-case
*> id: seconds_past_midnight_has_seven_fraction_digits
*> rules: [RV-15.80.3-3, DOC-A.1-171]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:15.80.3 RV3: "The implementor shall specify the precision to
*> which this value is returned." WiseOwl COBOL's is 100 nanoseconds,
*> seven fraction digits (DOC-A.1-171). The program takes the function
*> 1000 times. The seventh digit is not zero in nine values of ten, so
*> it is seen, and the eighth and the ninth are zero in every value.
*> Fails if the value has fewer digits (no seventh one is ever seen),
*> or more.
IDENTIFICATION DIVISION.
PROGRAM-ID. SECPREC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 V PIC 9(5)V9(9).
01 P REDEFINES V.
  05 FILLER PIC X(11).
  05 DIGIT-7 PIC 9.
  05 DIGITS-8-9 PIC 99.
01 SEVENTH PIC 9 VALUE 0.
01 MORE PIC 9 VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM 1000 TIMES
        COMPUTE V = FUNCTION SECONDS-PAST-MIDNIGHT
        IF DIGIT-7 NOT = 0 MOVE 1 TO SEVENTH END-IF
        IF DIGITS-8-9 NOT = 0 MOVE 1 TO MORE END-IF
    END-PERFORM
    IF SEVENTH = 1
        DISPLAY "A SEVENTH DIGIT" ELSE DISPLAY "NO SEVENTH DIGIT" END-IF
    IF MORE = 0
        DISPLAY "NO EIGHTH DIGIT" ELSE DISPLAY "AN EIGHTH DIGIT" END-IF
    STOP RUN.
