*>--- conformance-case
*> id: validate_stage_for_all_elements_first
*> rules: [2002-GR-14.8.46.3-4, 2014-GR-14.9.46.3-4, GR-14.9.50.4-4,
*>    GR-13.18.62.4-1, 2014-GR-13.18.62.3-1, 2002-GR-13.16.60.3-1]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*>---
*> §2002:14.8.46.3 GR4 (§2014:14.9.46.3 GR4, §2023:14.9.50.4 GR4): "Each stage is executed for all the elements
*> of the operand before each next stage." Stage b) is input distribution, the DESTINATION clause; stage d) is
*> relation validation, the INVALID clause.
*> The INVALID clause of A, the first element, asks for the value of D, and D is the DESTINATION of B, the last
*> element. D is 0 before the statement. B is 7, and it is moved to D before the condition of A is evaluated: A
*> is invalid on relation.
*> A compiler that executes all stages for A and then for B finds D = 0 and sets no error.
*> S2 takes the content of D when A has no error on format. §2023:13.18.62.4 GR1 (§2014:13.18.62.3 GR1,
*> §2002:13.16.60.3 GR1): the VALIDATE-STATUS clause "takes effect during the final, error indication stage", so D
*> has the value of B by then: 7, then 6. A compiler that applies the clause when the format stage is over moves
*> the content D had before the statement: 0, then 7.
IDENTIFICATION DIVISION.
PROGRAM-ID. VSFAE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC 9 VALUE 0.
01 REC.
   05 A PIC 9 INVALID WHEN D = 7.
   05 B PIC 9 DESTINATION IS D.
01 STAT.
   05 S1 PIC X VALIDATE-STATUS IS "R" WHEN ERROR ON RELATION FOR A.
   05 S2 PIC X VALIDATE-STATUS IS D WHEN NO ERROR ON FORMAT FOR A.
PROCEDURE DIVISION.
M-P.
    MOVE 1 TO A
    MOVE 7 TO B
    MOVE "-" TO S1
    MOVE "-" TO S2
    VALIDATE REC
    DISPLAY "FIRST  [" S1 "][" S2 "]"
    MOVE 6 TO B
    MOVE "-" TO S1
    MOVE "-" TO S2
    VALIDATE REC
    DISPLAY "SECOND [" S1 "][" S2 "]"
    STOP RUN.
