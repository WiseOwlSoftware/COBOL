*>--- conformance-case
*> id: validate_first_operand_before_the_second
*> rules: [GR-14.9.50.4-3, 2014-GR-14.9.46.3-3, 2002-GR-14.8.46.3-3]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2023:14.9.50.4 GR3 (§2014:14.9.46.3 GR3, §2002:14.8.46.3 GR3): with more than one identifier-1 "the result of executing
*> this statement is the same as if a separate VALIDATE statement had been written for each identifier-1 in the same
*> order as specified in the statement." So all stages of the first operand precede the first stage of the second.
*> SRC holds 5 and its destination is B of R2 (input distribution, stage two). B holds "X", which is invalid on format
*> (stage one). VALIDATE SRC R2: B is 5 when R2 is validated, NO ERROR, "V". VALIDATE R2 SRC: B is invalid when R2 is
*> validated, "E", and is 5 after the statement.
*> Fails if each stage is executed for all the operands before the next stage: "E" in the first statement.
IDENTIFICATION DIVISION.
PROGRAM-ID. VALOPFS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 SRC PIC 9 VALUE 5 DESTINATION IS B.
01 R2.
   05 B PIC 9.
01 R2X REDEFINES R2 PIC X.
01 ST PIC X
   VALIDATE-STATUS IS "E" WHEN ERROR ON FORMAT FOR B
   VALIDATE-STATUS IS "V" WHEN NO ERROR FOR B.
PROCEDURE DIVISION.
MAIN-P.
    MOVE "X" TO R2X
    MOVE "?" TO ST
    VALIDATE SRC R2
    DISPLAY "SRC R2 " ST " " R2X
    MOVE "X" TO R2X
    MOVE "?" TO ST
    VALIDATE R2 SRC
    DISPLAY "R2 SRC " ST " " R2X
    STOP RUN.
