*>--- conformance-case
*> id: combined_datetime_time_limit_with_leap_second
*> rules: [AR-15.17.3-2, 2014-AR-15.16.2-2]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.17.3 AR2: argument-2 of COMBINED-DATETIME "shall be in standard numeric time form". With LEAP-SECOND ON a value of
*> that form is "greater than or equal to zero and less than 86,401" (§2023:7.3.17.4 GR4).
*> 86400 is taken: day 1 plus 86400 / 100000. 86401 is an incorrect argument and sets EC-ARGUMENT-FUNCTION to exist
*> (§2023:15.3).
*> Fails if the directive takes the upper limit away, or if the limit stays at 86400.
>>LEAP-SECOND ON
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. M12CDL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 S PIC 9(5).
01 E PIC 9.9(6).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
H-P.
    DISPLAY "  INCORRECT".
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    DISPLAY "TIME 86400"
    MOVE 86400 TO S
    COMPUTE E = FUNCTION COMBINED-DATETIME(1 S)
    DISPLAY E
    DISPLAY "TIME 86401"
    MOVE 86401 TO S
    COMPUTE E = FUNCTION COMBINED-DATETIME(1 S)
    DISPLAY "END"
    STOP RUN.
