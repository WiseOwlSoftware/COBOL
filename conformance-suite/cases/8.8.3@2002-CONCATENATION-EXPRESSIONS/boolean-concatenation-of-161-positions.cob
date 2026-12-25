*>--- conformance-case
*> id: boolean-concatenation-of-161-positions
*> rules: [2002-SR-8.8.3.2-3]
*> source-format: free
*> flag: {kind: syntax, at: [2002]}
*> control: boolean-concatenation-of-164-positions-control
*>---
*> §2002:8.8.3.2 SR3: "For operands of class boolean, the length of the value
*> resulting from concatenation shall be less than or equal to 160 boolean
*> character positions." 40 hexadecimal digits make 160 positions, the value of
*> the control; one boolean position more makes 161, just over the limit.
IDENTIFICATION DIVISION.
PROGRAM-ID. BOOLCAT161.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 1(164) VALUE BX"FFFFFFFFFFFFFFFFFFFF" & BX"FFFFFFFFFFFFFFFFFFFF" & B"1".  *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "DONE"
    STOP RUN.
