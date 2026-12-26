*>--- conformance-case
*> id: computer-name-of-64-characters-control
*> rules: [SR-8.3.2.1-p1]
*> accept: {from: 2023}
*> source-format: free
*>---
*> The control of computer-name-of-64-characters: the same program without the violation.
IDENTIFICATION DIVISION.
PROGRAM-ID. SYSN64K.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OK".
    STOP RUN.
