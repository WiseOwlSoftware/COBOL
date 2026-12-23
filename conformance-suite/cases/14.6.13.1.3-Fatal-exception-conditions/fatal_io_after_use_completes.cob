*>--- conformance-case
*> id: fatal_io_after_use_completes
*> rules: [GR-14.6.13.1.3-3]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> 14.6.13.1.3 item 3: a fatal EC-I-O condition follows 9.1.13 first and then the rules for every fatal
*> condition.  OPEN INPUT of an absent file (status 35) runs the USE procedure; the procedure completes
*> normally and the run unit ends abnormally, so "after" is not displayed.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION. PROGRAM-ID. RC16FI.
ENVIRONMENT DIVISION. INPUT-OUTPUT SECTION. FILE-CONTROL.
SELECT F1 ASSIGN "nofile-e4.dat" FILE STATUS S1.
DATA DIVISION. FILE SECTION. FD F1. 01 F1R PIC X(3).
WORKING-STORAGE SECTION. 01 S1 PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D SECTION. USE AFTER EXCEPTION PROCEDURE ON INPUT.
P. DISPLAY "use " S1.
END DECLARATIVES.
M SECTION. Q.
OPEN INPUT F1
DISPLAY "after".
STOP RUN.
