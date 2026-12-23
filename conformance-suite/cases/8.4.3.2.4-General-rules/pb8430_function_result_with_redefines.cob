*>--- conformance-case
*> id: pb8430_function_result_with_redefines
*> rules: [GR-8.4.3.2.4-1]
*> accept: {from: 2002}
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB8430 - the result of a function whose returning item holds a REDEFINES clause.
*>
*> THE RULES. ISO §2023:8.4.3.2.4 GR1: "the description, class, and category of the temporary data item is
*> that specified by the description in the linkage section of the item specified in the RETURNING phrase".
*> §2023:13.18.44.4 GR1 gives a redefinition the storage of the item it redefines, so it adds nothing to the
*> size of the group.
*>
*> EXPECTED VALUES, DERIVED.
*>   PB8430R is A (4) with B over it, then C (2): 6 characters, "1234ZZ".
*>     FUNCTION LENGTH of the result is 6. STRING DELIMITED BY SIZE takes 6 characters, then "|".
*>     A JUSTIFIED receiver of 10 has 4 spaces before them. A comparison with a group of 6 is equal.
*>   PB8430T holds 3 occurrences of a group of 3 characters, each with a redefinition (one of them of a
*>     group): 9 characters, "ab1cd2ef3".
*> A temporary that gives a redefinition storage of its own has 10 and 21 characters.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8430R.
DATA DIVISION.
LINKAGE SECTION.
01 R.
   05 A PIC X(4).
   05 B REDEFINES A PIC 9(4).
   05 C PIC X(2).
PROCEDURE DIVISION RETURNING R.
    MOVE 1234 TO B
    MOVE "ZZ" TO C
    GOBACK.
END FUNCTION PB8430R.
IDENTIFICATION DIVISION.
FUNCTION-ID. PB8430T.
DATA DIVISION.
LINKAGE SECTION.
01 R.
   05 E OCCURS 3.
      10 G.
         15 G1 PIC X(2).
         15 G2 PIC 9.
      10 H REDEFINES G.
         15 H1 PIC X.
         15 H2 PIC X(2).
      10 K REDEFINES G PIC X.
PROCEDURE DIVISION RETURNING R.
    MOVE "ab1cd2ef3" TO R
    GOBACK.
END FUNCTION PB8430T.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8430M.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    FUNCTION PB8430R
    FUNCTION PB8430T.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(20) VALUE SPACES.
01 J PIC X(10) JUSTIFIED RIGHT.
01 P PIC 99 VALUE 1.
01 N PIC 99.
01 W.
   05 W1 PIC X(4) VALUE "1234".
   05 W2 PIC X(2) VALUE "ZZ".
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION LENGTH (PB8430R()) TO N
    DISPLAY "LENGTH " N
    STRING PB8430R() "|" DELIMITED BY SIZE INTO X WITH POINTER P
    DISPLAY "STRING [" X "] " P
    MOVE PB8430R() TO J
    DISPLAY "JUST   [" J "]"
    IF PB8430R() = W DISPLAY "EQUAL" ELSE DISPLAY "NOT EQUAL" END-IF
    MOVE FUNCTION LENGTH (PB8430T()) TO N
    DISPLAY "LENGTH " N
    MOVE SPACES TO X
    MOVE 1 TO P
    STRING PB8430T() "|" DELIMITED BY SIZE INTO X WITH POINTER P
    DISPLAY "STRING [" X "] " P
    STOP RUN.
END PROGRAM PB8430M.
