*>--- conformance-case
*> id: floating-debugging-line-in-the-second-program-control
*> rules: [2002-SR-6.3.4-p2]
*> accept: [2002]
*> source-format: free
*>---
*> The control of floating-debugging-line-in-the-second-program: the
*> debugging line of the second program stands after the
*> SOURCE-COMPUTER paragraph of that program (§2002:6.3.4). Neither
*> program has a DEBUGGING MODE clause, so the line is like a comment
*> line.
IDENTIFICATION DIVISION.
PROGRAM-ID. SECDBGK.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
PROCEDURE DIVISION.
P1.
    DISPLAY "FIRST".
    CALL "SECDBGK2".
    STOP RUN.
END PROGRAM SECDBGK.
IDENTIFICATION DIVISION.
PROGRAM-ID. SECDBGK2.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
>>D OBJECT-COMPUTER. SUITE-COMPUTER. *> <<
PROCEDURE DIVISION.
P2.
    DISPLAY "SECOND".
    EXIT PROGRAM.
END PROGRAM SECDBGK2.
