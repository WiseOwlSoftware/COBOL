*>--- conformance-case
*> id: delete_file_warning_condition_2023
*> rules: [GR-14.9.10.4-20]
*> accept: {from: 2023}
*> requires: [A.3-31, A.3-46]
*> source-format: free
*>---
*> §2023:14.9.10.4 GR20: after a successful DELETE FILE "a) Either I-O status value '00' or '05' is placed in the I-O status
*> associated with file-name-1", "b) If it is enabled, the level-3 EC-I-O exception condition associated with the I-O status value
*> is set to exist", and "d) If the ON EXCEPTION phrase is not specified in the DELETE FILE statement, any applicable input-output
*> exception processing statements are executed". The condition of a successful status other than 00 is EC-I-O-WARNING
*> (§2023:9.1.13.1).
*> The first DELETE FILE deletes the file, 00; the second finds none, 05, and the USE procedure of the condition runs.
*> "If it is enabled": for the third one checking is off, so no condition exists and the USE procedure does not run.
*> Fails if the condition is not set for 05, is set without checking, is set for 00, or does not run the USE procedure.
>>TURN EC-I-O-WARNING CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. DELWARN23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT OPTIONAL F ASSIGN TO "delwarn.dat" FILE STATUS IS ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
WORKING-STORAGE SECTION.
01 ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-W SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-WARNING.
D-W-P.
    DISPLAY "USE " ST " " FUNCTION EXCEPTION-STATUS.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT F
    CLOSE F
    DELETE FILE F
    DISPLAY "PRESENT " ST
    DELETE FILE F
    DISPLAY "ABSENT " ST
>>TURN EC-I-O-WARNING CHECKING OFF
    SET LAST EXCEPTION TO OFF
    DELETE FILE F
    IF FUNCTION EXCEPTION-STATUS = SPACES
        DISPLAY "UNCHECKED " ST " NO CONDITION"
    ELSE
        DISPLAY "UNCHECKED " ST " A CONDITION"
    END-IF
    STOP RUN.
