*>--- conformance-case
*> id: use_phrases_once_in_each_procedure_division
*> rules: [2002-SR-14.8.45.2-7, 2014-SR-14.9.45.2-7, SR-14.9.49.3-7,
*>    2002-SR-14.8.45.2-14, 2014-SR-14.9.45.2-14, SR-14.9.49.3-14]
*> accept: {from: 2002}
*> requires: [A.3-32]
*> source-format: free
*>---
*> §2023:14.9.49.3 SR7: "The INPUT, OUTPUT, I-O, and EXTEND phrases may each be specified only once in the
*> declaratives portion of a given procedure division." SR14: "The same pair of exception-name-2 and file-name-2 shall
*> not be specified in more than one USE statement within the same procedure division." (§2014:14.9.45.2 and
*> §2002:14.8.45.2, SR7 and SR14.) The program and the program it contains each have a USE statement ON INPUT and one for
*> the pair EC-I-O-AT-END and GF: once in each procedure division, so both are legal.
*> Each program reads an empty file of its own, open in the input mode: its own INPUT procedure runs. Each then reads
*> the empty global file GF, open in the I-O mode, to which no format 1 USE statement applies: its own procedure for the
*> pair runs.
*> A compiler that counts the phrases or the pairs of the whole source unit refuses the contained program.
>>TURN EC-I-O CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USEONCEA.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT GF ASSIGN TO "useonceg.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS GF-ST.
    SELECT AF ASSIGN TO "useoncea.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS AF-ST.
DATA DIVISION.
FILE SECTION.
FD GF GLOBAL.
01 GF-REC PIC X(4).
FD AF.
01 AF-REC PIC X(4).
WORKING-STORAGE SECTION.
01 GF-ST PIC XX GLOBAL.
01 AF-ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
A-I SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
A-I-P.
    DISPLAY "OUTER INPUT " AF-ST.
A-E SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE GF.
A-E-P.
    DISPLAY "OUTER PAIR " GF-ST.
END DECLARATIVES.
A-MAIN SECTION.
A-1.
    OPEN OUTPUT AF GF
    CLOSE AF GF
    OPEN INPUT AF
    READ AF
    CLOSE AF
    OPEN I-O GF
    READ GF
    CLOSE GF
    CALL "USEONCEB"
    DISPLAY "END"
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. USEONCEB.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT BF ASSIGN TO "useonceb.dat" ORGANIZATION IS SEQUENTIAL FILE STATUS IS BF-ST.
DATA DIVISION.
FILE SECTION.
FD BF.
01 BF-REC PIC X(4).
WORKING-STORAGE SECTION.
01 BF-ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
B-I SECTION.
    USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
B-I-P.
    DISPLAY "INNER INPUT " BF-ST.
B-E SECTION.
    USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE GF.
B-E-P.
    DISPLAY "INNER PAIR " GF-ST.
END DECLARATIVES.
B-MAIN SECTION.
B-1.
    OPEN OUTPUT BF
    CLOSE BF
    OPEN INPUT BF
    READ BF
    CLOSE BF
    OPEN I-O GF
    READ GF
    CLOSE GF
    EXIT PROGRAM.
END PROGRAM USEONCEB.
END PROGRAM USEONCEA.
