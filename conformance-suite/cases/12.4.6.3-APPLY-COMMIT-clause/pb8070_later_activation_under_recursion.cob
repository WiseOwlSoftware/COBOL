*>--- conformance-case
*> id: pb8070_later_activation_under_recursion
*> rules: [GR-12.4.6.3.4-3]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.12]
*> source-format: free
*> portable: unverified
*>---

*> §2023:12.4.6.3.4 GR3 over a runtime element whose clause is active already: its later activation by a recursive runtime element is
*> an attempt too. The first CALL, from the main program, activates the clause and raises nothing; the CALL from the recursive program
*> raises EC-FLOW-APPLY-COMMIT, so the called program does not run again.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070RM.
PROCEDURE DIVISION.
    CALL "PB8070RC"
    CALL "PB8070RR"
    STOP RUN.
END PROGRAM PB8070RM.
>>TURN EC-FLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070RR IS RECURSIVE.
PROCEDURE DIVISION.
DECLARATIVES.
D1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-FLOW.
P1.
    DISPLAY FUNCTION EXCEPTION-STATUS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
M.
    CALL "PB8070RC"
    DISPLAY "AFTER"
    GOBACK.
END PROGRAM PB8070RR.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8070RC.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
I-O-CONTROL.
    APPLY COMMIT ON W.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9 VALUE 1.
PROCEDURE DIVISION.
    DISPLAY "RUNS"
    GOBACK.
END PROGRAM PB8070RC.
