*>--- conformance-case
*> id: pb8201_one_size_name_checked
*> rules: [GR-14.7.5-p2, 2014-GR-14.7.4-p2, 2002-GR-14.6.4-p2]
*> accept: {from: 2002}
*> requires: [A.3-46, A.4.12]
*> source-format: free
*>---
*> kb/Work PB8201. 14.7.5 p2 (14.7.4 in 2014, 14.6.4 in 2002): "Any
*> exception condition, including EC-SIZE, that is raised during item
*> identification for the operands used during the execution of the
*> arithmetic statement is processed as defined for that exception
*> condition and execution of the arithmetic statement ceases."
*> Only EC-SIZE-ZERO-DIVIDE is checked. A zero divisor in an argument is
*> raised during item identification, so its declarative runs and the
*> statement ceases; the statement's own zero divisor, and its own result
*> too large for the receiver (EC-SIZE-TRUNCATION, not checked by the TURN
*> but by the phrase), are the ON phrase's.
>>TURN EC-SIZE-ZERO-DIVIDE CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8201ON.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC 9(4) VALUE 5.
01 Z PIC 9(4) VALUE 0.
01 A PIC 9(4) VALUE 7.
01 SA PIC X(4).
PROCEDURE DIVISION.
DECLARATIVES.
S1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-SIZE.
P1.
    DISPLAY "  DECL " FUNCTION EXCEPTION-STATUS.
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
M SECTION.
MP.
    MOVE 7 TO A
    DISPLAY "ARGUMENT"
    ADD FUNCTION SQRT(N / Z) TO A
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    MOVE 7 TO A
    DISPLAY "OWN DIVISION"
    COMPUTE A = FUNCTION ABS(N) / Z
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-COMPUTE
    MOVE A TO SA DISPLAY "  A=" SA
    MOVE 7 TO A
    DISPLAY "OWN RESULT"
    COMPUTE A = FUNCTION ABS(N) * 10000
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-COMPUTE
    MOVE A TO SA DISPLAY "  A=" SA
    MOVE 7 TO A
    DISPLAY "CONTROL"
    ADD FUNCTION SQRT(N - 1) TO A
      ON SIZE ERROR DISPLAY "  ON"
      NOT ON SIZE ERROR DISPLAY "  NOT"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    STOP RUN.
END PROGRAM PB8201ON.
