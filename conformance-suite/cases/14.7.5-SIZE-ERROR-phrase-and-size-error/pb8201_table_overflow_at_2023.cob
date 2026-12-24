*>--- conformance-case
*> id: pb8201_table_overflow_at_2023
*> rules: [GR-14.7.5-p2, GR-8.5.1.9.6-1, GR-14.9.49.4-13]
*> accept: {from: 2023}
*> requires: [A.3-46, A.4.4, A.4.12]
*> source-format: free
*>---
*> kb/Work PB8201. 14.7.5 p2 ends an arithmetic statement at an exception
*> condition of item identification, and "Execution resumes as indicated for
*> that exception condition." For EC-BOUND-OVERFLOW, 8.5.1.9.6 1) lets the
*> operation continue after a declarative "that executes a RESUME statement
*> with the NEXT STATEMENT phrase": the table grows to 5 elements and the sum
*> 5 + 6 is stored. It names no other completion. After a declarative that
*> completes normally "control is returned to an implicit CONTINUE statement
*> following the statement whose execution caused the exception" (14.9.49.4
*> GR13 a)), so the second ADD neither grows its table, which keeps its 2
*> elements, nor stores. The ON phrase runs in neither. COBOL-2014 finishes
*> the second ADD too: case pb8201_table_overflow_continues.
>>TURN EC-BOUND-OVERFLOW CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8201B3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 9(4) VALUE 7.
01 SA PIC X(4).
01 SC PIC 9(4).
01 RS PIC 9 VALUE 0.
01 W.
   05 E PIC 9(4) OCCURS DYNAMIC CAPACITY IN C1 FROM 2 TO 4.
01 W2.
   05 E2 PIC 9(4) OCCURS DYNAMIC CAPACITY IN C2 FROM 2 TO 4.
PROCEDURE DIVISION.
DECLARATIVES.
S1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-BOUND-OVERFLOW.
P1.
    DISPLAY "  DECL " FUNCTION EXCEPTION-STATUS.
    IF RS = 1 RESUME AT NEXT STATEMENT END-IF.
END DECLARATIVES.
M SECTION.
MP.
    MOVE 1 TO RS
    MOVE 7 TO A
    DISPLAY "RESUME"
    ADD 5 6 GIVING E(5)
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE C1 TO SC MOVE SC TO SA
    DISPLAY "  CAPACITY=" SA
    MOVE E(5) TO SA DISPLAY "  E=" SA
    MOVE 0 TO RS
    MOVE 7 TO A
    DISPLAY "NORMAL"
    ADD 5 6 GIVING E2(5)
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE C2 TO SC MOVE SC TO SA
    DISPLAY "  CAPACITY=" SA
    STOP RUN.
END PROGRAM PB8201B3.
