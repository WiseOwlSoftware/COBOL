*>--- conformance-case
*> id: suite23_source_computer_paragraph
*> rules: [GR-12.3.5.1-p1]
*> accept: {from: 2023}
*> source-format: free
*> portable: unverified
*>---
*> §2023:12.3.5.1: "The SOURCE-COMPUTER paragraph provides a means of describing the computer upon which the compilation unit is
*> to be compiled."
*> The description is a computer-name, or nothing, and then the source computer is the one on which the unit is compiled
*> (§2023:12.3.5.4 GR3). The four forms of the paragraph are written: with a name, with the two periods and no name,
*> with one period (§2023:12.3.5.3 SR1), and beside an OBJECT-COMPUTER paragraph of its own. The paragraph describes the
*> compilation, not the execution: each program computes the same 7, and the program contained in the first one too.
*> Fails if one of the forms is refused, or if the paragraph changes what a program does.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SRCA.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9B.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE E = 3 + 4
    DISPLAY "A NAME " E
    CALL "S23SRCI"
    CALL "S23SRCB"
    CALL "S23SRCC"
    CALL "S23SRCD"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SRCI.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE E = 3 + 4
    DISPLAY "CONTAINED " E
    GOBACK.
END PROGRAM S23SRCI.
END PROGRAM S23SRCA.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SRCB.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. .
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE E = 3 + 4
    DISPLAY "TWO PERIODS " E
    GOBACK.
END PROGRAM S23SRCB.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SRCC.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE E = 3 + 4
    DISPLAY "ONE PERIOD " E
    GOBACK.
END PROGRAM S23SRCC.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SRCD.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER.
OBJECT-COMPUTER. SUITE-COMPUTER.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 E PIC 9B.
PROCEDURE DIVISION.
SUB-P.
    COMPUTE E = 3 + 4
    DISPLAY "WITH OBJECT-COMPUTER " E
    GOBACK.
END PROGRAM S23SRCD.
