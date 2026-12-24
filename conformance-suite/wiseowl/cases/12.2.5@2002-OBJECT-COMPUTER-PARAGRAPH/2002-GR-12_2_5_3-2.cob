*>--- conformance-case
*> id: 2002-GR-12_2_5_3-2
*> rules: [2002-GR-12.2.5.3-2]
*> accept: [2002]
*> source-format: free
*> portable: unverified
*>---
*> §2002:12.2.5.3 GR2: "Computer-name-1 may provide a means for identifying equipment configuration, in which case
*> computer-name-1 and its implied configuration are specified by each implementor". WiseOwl COBOL's determination
*> (docs/CONFORMANCE.md 2002-DOC-B.1-100): a computer-name is accepted and selects no configuration. The program names
*> two computers, and the sum and the text come out as without the paragraphs. The row is ruled implementor-only
*> (conformance-suite/implementor-only.json); this test pins the choice.
IDENTIFICATION DIVISION.
PROGRAM-ID. OBJCOMP.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER-A.
OBJECT-COMPUTER. SUITE-COMPUTER-B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W PIC 9(3) VALUE 5.
01 E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    ADD 7 TO W
    MOVE W TO E
    DISPLAY "W=" E
    IF "A" < "B" DISPLAY "A BEFORE B" ELSE DISPLAY "B BEFORE A" END-IF
    STOP RUN.
