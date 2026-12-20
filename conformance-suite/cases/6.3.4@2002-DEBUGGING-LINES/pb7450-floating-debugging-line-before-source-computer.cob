*>--- conformance-case
*> id: pb7450-floating-debugging-line-before-source-computer
*> rules: [2002-SR-6.3.4-p2]
*> source-format: free
*> portable: unverified
*>---
>>SOURCE FORMAT FREE
*> §2002:6.3.4: "A debugging line may be written as any line in a
*> source unit after the SOURCE-COMPUTER paragraph." The >>D line below
*> stands in the IDENTIFICATION DIVISION, before that paragraph, so the
*> program is refused at the line (kb/Work PB7450).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB7450C.
>>D DATE-WRITTEN. TODAY.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
PROCEDURE DIVISION.
P1.
    DISPLAY "MAIN".
    STOP RUN.
