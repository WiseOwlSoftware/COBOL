*>--- conformance-case
*> id: exception_file_of_a_raised_io_condition
*> rules: [2014-RV-15.25.2-1, 2014-RV-15.26.2-1, 2014-RV-15.26-p1]
*> accept: [2014]
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> §2014:15.25.2 RV1 and §2014:15.26.2 RV1. a) The last exception status is
*> no EC-I-O condition: two zeros. c) An OPEN of a file that is not there:
*> the I-O status 35 and the file-name "exactly as specified in the SELECT
*> clause", in capitals and small letters. b) A RAISE statement that names
*> an EC-I-O condition, a GOBACK and an EXIT PROGRAM whose RAISING phrase
*> names one: two spaces each time. The OPEN fails again before each of the
*> two calls, so the last exception status is another one before them.
*> Each line shows EXCEPTION-FILE between brackets. EXCEPTION-FILE-N stands
*> in a STRING statement with a national item, where every operand is of
*> class national if one is (§2014:14.9.39.2 SR1).
*> Fails if the name is written in capitals, if the value of the RAISE
*> statement is that of the OPEN, or if the N form is alphanumeric.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCRAISE.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT Lost-File ASSIGN TO "exclost.dat".
DATA DIVISION.
FILE SECTION.
FD Lost-File.
01 LOST-REC PIC X(5).
WORKING-STORAGE SECTION.
01 R PIC N(16).
01 W PIC N(16).
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O.
H-P.
    PERFORM SHOW-LAST
    RESUME AT NEXT STATEMENT.
SHOW-LAST.
    MOVE ALL N"*" TO R
    STRING N"[" FUNCTION EXCEPTION-FILE-N N"]" DELIMITED BY SIZE INTO R
    IF R = W DISPLAY "LAST [" FUNCTION EXCEPTION-FILE "] AND NATIONAL"
    ELSE DISPLAY "LAST [" FUNCTION EXCEPTION-FILE "] NATIONAL WRONG" END-IF.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    MOVE N"[00]************" TO W
    PERFORM SHOW-LAST
    MOVE N"[35Lost-File]***" TO W
    OPEN INPUT Lost-File
    MOVE N"[  ]************" TO W
    RAISE EXCEPTION EC-I-O-AT-END
    MOVE N"[35Lost-File]***" TO W
    OPEN INPUT Lost-File
    MOVE N"[  ]************" TO W
    DISPLAY "GOBACK"
    CALL "EXCRGOB"
    MOVE N"[35Lost-File]***" TO W
    OPEN INPUT Lost-File
    MOVE N"[  ]************" TO W
    DISPLAY "EXIT"
    CALL "EXCREXI"
    DISPLAY "END"
    STOP RUN.
END PROGRAM EXCRAISE.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCRGOB.
PROCEDURE DIVISION.
    GOBACK RAISING EXCEPTION EC-I-O-AT-END.
END PROGRAM EXCRGOB.
IDENTIFICATION DIVISION.
PROGRAM-ID. EXCREXI.
PROCEDURE DIVISION.
    EXIT PROGRAM RAISING EXCEPTION EC-I-O-AT-END.
END PROGRAM EXCREXI.
