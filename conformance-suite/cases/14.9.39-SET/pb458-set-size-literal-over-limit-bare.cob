*>--- conformance-case
*> id: pb458-set-size-literal-over-limit-bare
*> rules: [SR-14.9.39.3-34]
*> flag: {kind: syntax, at: {from: 2023}}
*> control: pb458-set-size-literal-over-limit-bare-control
*> requires: [A.4.5]
*> source-format: free
*>---
*> §2023:14.9.39.3 SR34: "Integer-2 shall be non-negative, and shall be equal to or less than the maximum size of
*> data-name-3". The LIMIT phrase makes that size 8. The words SIZE OF are optional in the format (§2023:14.9.39.2,
*> format 16), and the marked statement leaves them out.
*> Fails if integer-2 is checked only where SIZE OF is written.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB458N3.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 D PIC X DYNAMIC LENGTH LIMIT IS 8.
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE "ABC" TO D
    SET D TO 99 *> <<
    DISPLAY "DONE"
    STOP RUN.
