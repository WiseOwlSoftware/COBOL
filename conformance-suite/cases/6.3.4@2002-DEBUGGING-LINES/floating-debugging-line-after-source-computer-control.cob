*>--- conformance-case
*> id: floating-debugging-line-after-source-computer-control
*> rules: [2002-SR-6.3.4-p2]
*> accept: [2002]
*> source-format: free
*>---
*> The control of pb7450-floating-debugging-line-before-source-computer:
*> the debugging line stands after the SOURCE-COMPUTER paragraph
*> (§2002:6.3.4). The program has no DEBUGGING MODE clause, so the line
*> is like a comment line.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7450F.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
>>D OBJECT-COMPUTER. SUITE-COMPUTER. *> <<
PROCEDURE DIVISION.
P1.
    DISPLAY "MAIN".
    STOP RUN.
