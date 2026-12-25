*>--- conformance-case
*> id: boolean-concatenation-of-164-positions
*> rules: [2002-SR-8.8.3.2-3]
*> source-format: free
*> flag: {kind: syntax, at: [2002]}
*> control: boolean-concatenation-of-164-positions-control
*>---
*> §2002:8.8.3.2 SR3: "For operands of class boolean, the length of the value
*> resulting from concatenation shall be less than or equal to 160 boolean
*> character positions." 20 and 21 hexadecimal digits make 164.
*> The whole concatenation expression stands on the marked line, so a
*> report of any of its operands is a report at that line.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOLCAT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 1(164) VALUE BX"FFFFFFFFFFFFFFFFFFFF" & BX"FFFFFFFFFFFFFFFFFFFFF".  *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "DONE"
    STOP RUN.
