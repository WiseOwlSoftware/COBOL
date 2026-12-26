*>--- conformance-case
*> id: pop_turn_restores_every_condition
*> rules: [GR-7.3.20.4-1]
*> accept: {from: 2023}
*> requires: [A.3-46]
*> source-format: free
*>---
*> §2023:7.3.20.4 GR1: "In the case where there may be multiple occurrences of the directive, such as a DEFINE directive, all
*> instances of that directive are restored."
*> Two TURN directives turn the checking for two exception conditions on. PUSH TURN saves that, two more turn it off, and
*> POP TURN restores it: the USE procedure runs for the overflow of STRING and for that of UNSTRING. Both conditions are
*> nonfatal, so the program goes on.
*> Fails if one TURN directive alone is restored: one name is missing.
IDENTIFICATION DIVISION.
PROGRAM-ID. POPTURNS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SHORT-ITEM PIC X(3).
01 LIST-ITEM PIC X(5) VALUE "A,B,C".
01 PART-1 PIC X.
01 PART-2 PIC X.
01 EXC PIC X(31).
PROCEDURE DIVISION.
DECLARATIVES.
D-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-OVERFLOW-STRING EC-OVERFLOW-UNSTRING.
D-P.
    MOVE FUNCTION EXCEPTION-STATUS TO EXC
    DISPLAY EXC.
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
>>TURN EC-OVERFLOW-STRING CHECKING ON
>>TURN EC-OVERFLOW-UNSTRING CHECKING ON
>>PUSH TURN
>>TURN EC-OVERFLOW-STRING CHECKING OFF
>>TURN EC-OVERFLOW-UNSTRING CHECKING OFF
    STRING "ABCDEFG" DELIMITED BY SIZE INTO SHORT-ITEM
    UNSTRING LIST-ITEM DELIMITED BY "," INTO PART-1 PART-2
    DISPLAY "OFF"
>>POP TURN
    STRING "ABCDEFG" DELIMITED BY SIZE INTO SHORT-ITEM
    UNSTRING LIST-ITEM DELIMITED BY "," INTO PART-1 PART-2
    DISPLAY "END"
    STOP RUN.
