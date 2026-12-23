*>--- conformance-case
*> id: pb8201_conversion_of_operand_content
*> rules: [2014-GR-14.7.4-p2, 2002-GR-14.6.4-p2, 2014-GR-14.6.12.1.3-2,
*>    2002-GR-14.5.12.1.3-2, DOC-A.1-31]
*> accept: [2002, 2014]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8201. A character with no one-byte image, read through a binary
*> view, is the byte "?" (63) and raises the nonfatal EC-DATA-CONVERSION
*> (WiseOwl COBOL's determination DOC-A.1-31). Read as a subscript or in a
*> function's argument it is raised during item identification, and the
*> statement ceases (2014:14.7.4 p2). Read as the content of the statement's own
*> operand it is not a step of item identification (2014:14.6.4), so after the
*> declarative "execution continues as specified in the statement for normal
*> execution" (2014:14.6.12.1.3 2), 2002:14.5.12.1.3 2)): 7 + 63 = 70.
*> COBOL-2023 leaves the statement there too: case
*> pb8201_conversion_of_operand_content_at_2023.
>>TURN EC-DATA-CONVERSION CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8201CV.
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
END PROGRAM PB8201CV.
