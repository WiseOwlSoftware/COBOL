*>--- conformance-case
*> id: constant-length-subscript-expression
*> rules: [2014-SR-13.10.2-3, SR-13.10.3-3]
*> flag: {kind: syntax, at: {from: 2014}}
*> control: constant-length-subscript-expression-control
*> source-format: free
*>---
*> §2014:13.10.2 SR3 (§2023:13.10.3 SR3): "All subscripts of data-name-1 and data-name-2 shall be literals." The
*> subscript 1 + 1 is an arithmetic expression and so no literal, though both its operands are literals. The control has
*> the literal 2. Fails if only a subscript that holds a data-name is refused.
IDENTIFICATION DIVISION.
PROGRAM-ID. CLSUBX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 E PIC X(3) OCCURS 4.
01 K CONSTANT AS LENGTH OF E (1 + 1).  *> <<
01 N PIC 9(2) VALUE 0.
PROCEDURE DIVISION.
MAIN-P.
    MOVE K TO N
    IF N = 3 DISPLAY "K IS 3" ELSE DISPLAY "K IS NOT 3" END-IF
    STOP RUN.
