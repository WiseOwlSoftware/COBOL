*>--- conformance-case
*> id: floating-debugging-line-in-the-second-program
*> rules: [2002-SR-6.3.4-p2]
*> flag: {kind: syntax, at: [2002]}
*> control: floating-debugging-line-in-the-second-program-control
*> source-format: free
*>---
*> §2002:6.3.4: "A debugging line may be written as any line in a source
*> unit after the SOURCE-COMPUTER paragraph." The group has two source
*> units. The marked debugging line stands after the paragraph of the
*> first, and before the paragraph of its own source unit. What it holds
*> is a paragraph in its place, so that nothing else is wrong.
*> Fails if the paragraph of the first source unit serves the second.
IDENTIFICATION DIVISION.
PROGRAM-ID. SECDBGR.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
PROCEDURE DIVISION.
P1.
    DISPLAY "FIRST".
    CALL "SECDBGR2".
    STOP RUN.
END PROGRAM SECDBGR.
IDENTIFICATION DIVISION.
PROGRAM-ID. SECDBGR2.
>>D OPTIONS. ARITHMETIC IS NATIVE. *> <<
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
PROCEDURE DIVISION.
P2.
    DISPLAY "SECOND".
    EXIT PROGRAM.
END PROGRAM SECDBGR2.
