*>--- conformance-case
*> id: pb8066-program-address-numeric-literal
*> rules: [FMT-8.4.3.13.2, SR-8.4.3.13.3-2, 2002-FMT-8.4.2.12.1,
*>    2002-SR-8.4.2.12.2-2, 2014-SR-8.4.2.13.2-2]
*> source-format: free
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb8066-program-address-numeric-literal-control
*>---
*> "Literal-1 shall be an alphanumeric or national literal" (§2023:8.4.3.13.3 SR2, §2014:8.4.2.13.2 SR2,
*> §2002:8.4.2.12.2 SR2). The literal 5 of ADDRESS OF PROGRAM is numeric: refused at the literal (COBOL2157),
*> where the message named the statement after it (kb/Work PB8066).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8066P.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MP.
    SET PP TO ADDRESS OF PROGRAM 5  *> <<
    DISPLAY "x"
    STOP RUN.
