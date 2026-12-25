*>--- conformance-case
*> id: exception_status_value
*> rules: [RV-15.6-T21.27, RV-15.33.1-p2, FMT-15.33.2, RV-15.33.3-1,
*>    2014-RV-15.30.2-1, 2002-RV-15.28.2-1, 2002-RV-15.5-T22.23, 2014-RV-15.6-T22.24]
*> accept: {from: 2002}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:15.33.3 RV1: 31 characters, left-justified and filled with
*> spaces: spaces when there is no exception, the name of the last
*> exception in capitals though the source writes it in small letters,
*> and EXCEPTION-OBJECT when the last exception is an object. The size
*> error of ADD, whose result is too large for its item, is EC-SIZE-
*> TRUNCATION (§2023:14.7.5); it takes the place of the condition
*> before it. NATIONAL-OF takes no national argument, which shows that
*> the value is alphanumeric.
*> Fails if the name is given as it is written, cut or filled to
*> another size, or if the object has another text.
>>TURN EC-USER EC-SIZE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXSTVAL.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS EXSTCLS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC 9 VALUE 9.
01 O USAGE OBJECT REFERENCE EXSTCLS.
01 NAT PIC N(31).
01 LE PIC Z9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION OBJECT EXSTCLS.
H-P.
    DISPLAY "OBJECT  [" FUNCTION EXCEPTION-STATUS "]".
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    DISPLAY "NONE    [" FUNCTION EXCEPTION-STATUS "]"
    raise exception ec-user-small
    DISPLAY "USER    [" FUNCTION EXCEPTION-STATUS "]"
    ADD 1 TO X
        ON SIZE ERROR
            DISPLAY "SIZE    [" FUNCTION EXCEPTION-STATUS "]"
    END-ADD
    MOVE FUNCTION LENGTH(FUNCTION EXCEPTION-STATUS) TO LE
    DISPLAY "LENGTH " LE
    MOVE FUNCTION NATIONAL-OF(FUNCTION EXCEPTION-STATUS) TO NAT
    IF NAT = FUNCTION NATIONAL-OF("EC-SIZE-TRUNCATION")
        DISPLAY "TAKEN AS ALPHANUMERIC"
    END-IF
    INVOKE EXSTCLS "New" RETURNING O
    RAISE O
    DISPLAY "END"
    STOP RUN.
END PROGRAM EXSTVAL.
IDENTIFICATION DIVISION.
CLASS-ID. EXSTCLS INHERITS FROM BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
END CLASS EXSTCLS.
