*>--- conformance-case
*> id: 2002-SR-8_8_3_2-2
*> rules: [2002-SR-8.8.3.2-2]
*> source-format: free
*> flag: {kind: syntax, at: [2002]}
*> control: 2002-SR-8_8_3_2-2-control
*>---
*> §2002:8.8.3.2 SR2: "For operands of class alphanumeric, the length of the
*> value resulting from concatenation shall be less than or equal to 160
*> alphanumeric character positions." 80 and 81 positions make 161.
*> The whole concatenation expression stands on the marked line, so a
*> report of any of its operands is a report at that line.
IDENTIFICATION DIVISION.
PROGRAM-ID. CAT161.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC X(161) VALUE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA" & "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB".  *> <<
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "DONE"
    STOP RUN.
