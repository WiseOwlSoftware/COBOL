*>--- conformance-case
*> id: pb780-call-numeric-constant
*> rules: [SR-13.10.3-2, 2014-SR-13.10.2-2, 2002-SR-13.9.2-2]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb780-call-numeric-constant-control
*> source-format: free
*>---
*> §2023:13.10.3 SR2 (§2014:13.10.2 SR2, §2002:13.9.2 SR2): "constant-name-1 may be used anywhere that a format specifies a
*> literal of the class and category of constant-name-1". The CALL statement specifies "an alphanumeric or national literal"
*> (§2023:14.9.4.3 SR2), and K9 stands for the numeric literal 42 (kb/Work PB780).
*> Fails if a constant-name is accepted wherever a literal may stand, whatever its class.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB780CN9.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 K9 CONSTANT AS 42.
PROCEDURE DIVISION.
MAIN-P.
    CALL K9 *> <<
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB780CNS.
PROCEDURE DIVISION.
SUB-P.
    DISPLAY "CALLED"
    EXIT PROGRAM.
END PROGRAM PB780CNS.
END PROGRAM PB780CN9.
