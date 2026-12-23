*>--- conformance-case
*> id: pb8201_conversion_of_operand_content_at_2023
*> rules: [GR-14.7.5-p2, GR-14.6.13.1.4-3, GR-14.9.49.4-13, DOC-A.1-31]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8201. A character with no one-byte image, read through a binary
*> view, is the byte "?" (63) and raises the nonfatal EC-DATA-CONVERSION
*> (WiseOwl COBOL's determination DOC-A.1-31). Read as a subscript or in a
*> function's argument it is raised during item identification, and the
*> statement ceases (14.7.5 p2). Read as the content of the statement's own
*> operand it is not a step of item identification (14.6.4), so the
*> rule of the USE statement decides: after a declarative that completes
*> normally "control is returned to an implicit CONTINUE statement following
*> the statement whose execution caused the exception" (14.9.49.4 GR13 a)),
*> and A keeps 7. COBOL-2002 and COBOL-2014 finish the statement: case
*> pb8201_conversion_of_operand_content.
>>TURN EC-DATA-CONVERSION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8201C3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G.
   05 GA PIC X.
01 V REDEFINES G.
   05 B BINARY-CHAR UNSIGNED.
01 TT.
   05 T PIC 9(4) OCCURS 99 VALUE 1.
01 A PIC 9(4) VALUE 7.
01 SA PIC X(4).
PROCEDURE DIVISION.
DECLARATIVES.
S1 SECTION.
    USE AFTER EXCEPTION CONDITION EC-DATA-CONVERSION.
P1.
    DISPLAY "  DECL " FUNCTION EXCEPTION-STATUS.
END DECLARATIVES.
M SECTION.
MP.
    MOVE "€" TO GA
    MOVE 7 TO A
    DISPLAY "SENDING SUBSCRIPT"
    ADD T(B) TO A
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    MOVE 7 TO A
    DISPLAY "RECEIVING SUBSCRIPT"
    ADD 5 TO T(B)
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE T(63) TO SA DISPLAY "  T=" SA
    MOVE 7 TO A
    DISPLAY "ARGUMENT"
    ADD FUNCTION ABS(B) TO A
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    MOVE 7 TO A
    DISPLAY "CONTENT"
    ADD B TO A
      ON SIZE ERROR DISPLAY "  ON"
    END-ADD
    MOVE A TO SA DISPLAY "  A=" SA
    STOP RUN.
END PROGRAM PB8201C3.
