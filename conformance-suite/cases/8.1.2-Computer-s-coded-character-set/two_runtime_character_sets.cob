*>--- conformance-case
*> id: two_runtime_character_sets
*> rules: [GR-8.1.2-p4, GR-8.1.2-p9]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.1.2 p4: "The runtime computer's coded character set consists of a coded character set used to represent data described
*> as usage display and a coded character set used to represent data described as usage national". p9 has the implementor specify
*> the characters of each and their encoding. Which they are is its choice, but both hold the characters of the COBOL character
*> repertoire, since a literal of either class may be written with them.
*> A holds the 81 basic characters as usage display and N as usage national. NATIONAL-OF gives the national one of each
*> alphanumeric one, DISPLAY-OF gives it back, and a relation finds the two equal (the first count is of the characters for
*> which one of these does not hold). No two of them are one character in either set (the second count).
*> Fails if there is no set of its own for national data, if a character of the repertoire is missing from either set, or if two
*> of them share a code.
IDENTIFICATION DIVISION.
PROGRAM-ID. S23C8SET.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC X(81) VALUE "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 +-*/=$,;.'()><&:_""".
01 N PIC N(81) VALUE N"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 +-*/=$,;.'()><&:_""".
01 I PIC 99.
01 J PIC 99.
01 K PIC 99.
01 BAD PIC 99 VALUE 0.
01 SHARED PIC 9(4) VALUE 0.
01 E PIC ZZZ9.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 81
        IF FUNCTION NATIONAL-OF(A(I:1)) NOT = N(I:1) OR FUNCTION DISPLAY-OF(N(I:1)) NOT = A(I:1) OR A(I:1) NOT = N(I:1)
            ADD 1 TO BAD
        END-IF
    END-PERFORM
    MOVE BAD TO E
    DISPLAY "WITHOUT A COUNTERPART " E
    PERFORM VARYING I FROM 1 BY 1 UNTIL I > 80
        ADD 1 TO I GIVING K
        PERFORM VARYING J FROM K BY 1 UNTIL J > 81
            IF A(I:1) = A(J:1) OR N(I:1) = N(J:1) ADD 1 TO SHARED END-IF
        END-PERFORM
    END-PERFORM
    MOVE SHARED TO E
    DISPLAY "SHARED CODES " E
    IF A = N DISPLAY "THE TWO AGREE" ELSE DISPLAY "THE TWO DIFFER" END-IF
    MOVE FUNCTION LENGTH(FUNCTION NATIONAL-OF(A)) TO E
    DISPLAY "NATIONAL CHARACTERS " E
    STOP RUN.
