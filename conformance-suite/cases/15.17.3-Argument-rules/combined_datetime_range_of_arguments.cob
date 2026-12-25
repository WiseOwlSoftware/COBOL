*>--- conformance-case
*> id: combined_datetime_range_of_arguments
*> rules: [AR-15.17.3-1, AR-15.17.3-2, 2014-AR-15.16.2-1, 2014-AR-15.16.2-2]
*> accept: {from: 2014}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2023:15.17.3 AR1: argument-1 is in integer date form, a day number
*> from 1 (1601-01-01) through 3,067,671 (9999-12-31), §2023:15.5.2. AR2:
*> argument-2 is in standard numeric time form, "greater than or equal to
*> zero and less than 86,400" with no LEAP-SECOND directive.
*> The first and the last value of each range are taken: the date plus
*> the seconds divided by 100000. The nearest value outside each limit
*> sets EC-ARGUMENT-FUNCTION to exist (§2023:15.3).
*> Fails if a limit is not tested, or is tested one too early.
>>TURN EC-ARGUMENT-FUNCTION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. CDTRANGE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC S9(8).
01 S PIC S9(5)V9.
01 E PIC Z(7)9.9(6).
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
    MOVE 1 TO D MOVE 0 TO S
    COMPUTE E = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY E
    MOVE 3067671 TO D MOVE 86399.9 TO S
    COMPUTE E = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY E
    DISPLAY "DATE 0"
    MOVE 0 TO D
    COMPUTE E = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY "DATE 3067672"
    MOVE 3067672 TO D
    COMPUTE E = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY "TIME -0.1"
    MOVE 1 TO D MOVE -0.1 TO S
    COMPUTE E = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY "TIME 86400"
    MOVE 86400 TO S
    COMPUTE E = FUNCTION COMBINED-DATETIME(D S)
    DISPLAY "END"
    STOP RUN.
