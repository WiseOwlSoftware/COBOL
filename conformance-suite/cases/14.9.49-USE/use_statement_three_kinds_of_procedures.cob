*>--- conformance-case
*> id: use_statement_three_kinds_of_procedures
*> rules: [GR-14.9.49.1-p1, GR-14.9.49.4-1]
*> accept: {from: 2023}
*> requires: [A.1-159, A.4.11]
*> source-format: free
*>---
*> §2023:14.9.49.1 p1: the USE statement specifies procedures for error
*> handling "in addition to the standard procedures", "a procedure to be
*> executed just before the printing of the designated report group", and
*> procedures executed after the detection of exception conditions.
*> §2023:14.9.49.4 GR1: "The USE statement defines the conditions calling for
*> the execution of the use procedures."
*> One program has the three kinds. START comes first: the procedures do not
*> run when the program starts, and each runs once, at its own condition: the
*> at end condition of the READ, whose status 10 the input-output system sets
*> as well; the GENERATE; the RAISE. The report procedure moves N to the source
*> item that held O. The printed line, read back one character at a time, holds
*> N, so the procedure ran before the line was printed. A compiler that runs it
*> afterwards prints O; one that executes the declaratives as ordinary
*> procedures shows their lines before START.
>>TURN EC-USER-A CHECKING ON
IDENTIFICATION DIVISION.
PROGRAM-ID. USE3KND.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "use3knd.dat" ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS F-ST.
    SELECT RPT ASSIGN TO "use3knd.rpt" ORGANIZATION IS SEQUENTIAL.
    SELECT RD-BACK ASSIGN TO "use3knd.rpt"
        ORGANIZATION IS SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
FD RPT REPORT IS R-1.
FD RD-BACK.
01 RB-CH PIC X.
WORKING-STORAGE SECTION.
01 F-ST PIC XX VALUE "--".
01 SRC PIC X VALUE "O".
01 SEEN PIC X VALUE "-".
01 EOF-SW PIC X VALUE "N".
REPORT SECTION.
RD R-1.
01 DET-1 TYPE DE LINE PLUS 1.
   02 COLUMN 1 PIC X SOURCE IS SRC.
PROCEDURE DIVISION.
DECLARATIVES.
E-S SECTION.
    USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
E-P.
    DISPLAY "FILE PROCEDURE " F-ST.
R-S SECTION.
    USE BEFORE REPORTING DET-1.
R-P.
    DISPLAY "REPORT PROCEDURE"
    MOVE "N" TO SRC.
C-S SECTION.
    USE AFTER EXCEPTION CONDITION EC-USER-A.
C-P.
    DISPLAY "CONDITION PROCEDURE".
END DECLARATIVES.
MAIN-S SECTION.
MAIN-P.
    DISPLAY "START"
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    DISPLAY "READ"
    READ F
    DISPLAY "READ ENDED " F-ST
    CLOSE F
    OPEN OUTPUT RPT
    INITIATE R-1
    DISPLAY "GENERATE"
    GENERATE DET-1
    DISPLAY "GENERATE ENDED"
    TERMINATE R-1
    CLOSE RPT
    DISPLAY "RAISE"
    RAISE EXCEPTION EC-USER-A
    DISPLAY "RAISE ENDED"
    OPEN INPUT RD-BACK
    PERFORM UNTIL EOF-SW = "Y"
        READ RD-BACK
            AT END MOVE "Y" TO EOF-SW
            NOT AT END
                IF RB-CH = "O" OR RB-CH = "N"
                    MOVE RB-CH TO SEEN
                END-IF
        END-READ
    END-PERFORM
    CLOSE RD-BACK
    DISPLAY "PRINTED " SEEN
    STOP RUN.
