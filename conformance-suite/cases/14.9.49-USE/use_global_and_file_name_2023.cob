*>--- conformance-case
*> id: use_global_and_file_name_2023
*> rules: [GR-14.9.49.4-4, GR-14.9.49.4-5, FMT-14.9.49.2, GR-14.9.49.4-3, GR-14.9.49.4-6]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:14.9.49.4 GR4: the declarative is "a) the qualifying declarative in the source element that contains the statement that
*> caused the condition to exist, b) a qualifying declarative with the GLOBAL attribute in the next inclusive directly
*> containing source element. This step is repeated". GR5: "Within a given procedure division, a USE statement specifying
*> file-name-1 takes precedence over any USE statements specifying an INPUT, OUTPUT, I-O, or EXTEND phrase."
*> Every condition is the at end condition of a READ statement without the AT END phrase, on a file open in the input mode.
*> A holds two USE statements: GLOBAL for the input mode, and one for F1. In A the READ of F1 selects the one for F1 (GR5) and
*> the READ of F2 the one for the mode. B, in A, has its own for F1; the READ of F1 in B selects it (GR4a), and the READ of F2
*> in B selects the GLOBAL one of A (GR4b). C, in B, has none: the READ of F2 in C passes B and selects the one of A (GR4b).
*> Fails if a READ selects another declarative or more than one.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEGLFN23.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F1 ASSIGN TO "useglf1.dat".
    SELECT F2 ASSIGN TO "useglf2.dat".
DATA DIVISION.
FILE SECTION.
FD F1 IS GLOBAL.
01 F1-REC PIC X.
FD F2 IS GLOBAL.
01 F2-REC PIC X.
PROCEDURE DIVISION.
DECLARATIVES.
A-MODE SECTION.
    USE GLOBAL AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
A-MODE-P.
    DISPLAY "A MODE".
A-FILE SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
A-FILE-P.
    DISPLAY "A FILE".
END DECLARATIVES.
A-MAIN SECTION.
A-P.
    OPEN OUTPUT F1 F2
    CLOSE F1 F2
    OPEN INPUT F1 F2
    DISPLAY "F1 IN A"
    READ F1
    DISPLAY "F2 IN A"
    READ F2
    CALL "USEGLFN23B"
    CLOSE F1 F2
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEGLFN23B.
PROCEDURE DIVISION.
DECLARATIVES.
B-FILE SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
B-FILE-P.
    DISPLAY "B FILE".
END DECLARATIVES.
B-MAIN SECTION.
B-P.
    CLOSE F1 F2
    OPEN INPUT F1 F2
    DISPLAY "F1 IN B"
    READ F1
    DISPLAY "F2 IN B"
    READ F2
    CALL "USEGLFN23C"
    GOBACK.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEGLFN23C.
PROCEDURE DIVISION.
C-P.
    CLOSE F2
    OPEN INPUT F2
    DISPLAY "F2 IN C"
    READ F2
    GOBACK.
END PROGRAM USEGLFN23C.
END PROGRAM USEGLFN23B.
END PROGRAM USEGLFN23.
