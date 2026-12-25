*>--- conformance-case
*> id: g2-concat-national-161
*> rules: [2002-SR-8.8.3.2-4]
*> source-format: free
*> flag: {kind: syntax, at: [2002]}
*> control: g2-concat-national-161-control
*>---
*> §2002:8.8.3.2 SR4: "For operands of class national, the length of the
*> value resulting from concatenation shall be less than or equal to 160
*> national character positions." 80 and 81 positions make 161.
*> The whole concatenation expression stands on the marked line, so a
*> report of any of its operands is a report at that line.
IDENTIFICATION DIVISION.
PROGRAM-ID. G2CAT04.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC N(170) VALUE N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" & N"BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB".  *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "OK"
    STOP RUN.
