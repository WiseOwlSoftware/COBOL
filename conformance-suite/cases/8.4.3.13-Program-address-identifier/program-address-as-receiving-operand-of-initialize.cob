*>--- conformance-case
*> id: program-address-as-receiving-operand-of-initialize
*> rules: [SR-8.4.3.13.3-4, 2014-SR-8.4.2.13.2-4, 2002-SR-8.4.2.12.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: program-address-as-receiving-operand-of-initialize-control
*> source-format: free
*>---
*> §2023:8.4.3.13.3 SR4 (§2014:8.4.2.13.2 SR4, §2002:8.4.2.12.2 SR4):
*> "This identifier format shall not be specified as a receiving operand."
*> The operand of INITIALIZE is a receiving operand (§2002:14.8.19.2 SR6),
*> and it may be of class pointer (SR1), so only the rule of the
*> program-address-identifier forbids the marked statement.
*> A compiler that looks for the identifier in the SET statement alone
*> accepts the program.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BPAI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 PP USAGE PROGRAM-POINTER.
PROCEDURE DIVISION.
MAIN-P.
    SET PP TO ADDRESS OF PROGRAM "R3BPAIS"
    INITIALIZE ADDRESS OF PROGRAM "R3BPAIS" *> <<
    IF PP = NULL DISPLAY "NULL" ELSE DISPLAY "NOT NULL" END-IF
    STOP RUN.
END PROGRAM R3BPAI.
IDENTIFICATION DIVISION.
PROGRAM-ID. R3BPAIS.
PROCEDURE DIVISION.
MAIN-P.
    GOBACK.
END PROGRAM R3BPAIS.
