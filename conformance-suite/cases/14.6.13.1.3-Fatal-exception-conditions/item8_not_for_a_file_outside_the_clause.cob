*>--- conformance-case
*> id: item8_not_for_a_file_outside_the_clause
*> rules: [GR-14.6.13.1.3-8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3, A.4.12]
*> source-format: free
*>---
*> §2023:14.6.13.1.3 8): "However, if there is a fatal exception condition for a file subject to an active APPLY COMMIT
*> clause, then a ROLLBACK statement is executed unconditionally." The condition here is that of a file the clause does not
*> name: PLAIN is read while it is open in the output mode (I-O status 47, fatal), checking is not enabled, and its USE
*> procedure ends in RESUME AT NEXT STATEMENT. So no ROLLBACK is executed: the item WS-COUNT keeps the 2 it has after the
*> COMMIT, and record 2 of RELF, written after the COMMIT, is in the file.
*> pb3542_item8_before_resume_at_procedure is the program where the file is subject to the clause.
*> Fails (COUNT=   1, RECORD 2 ABSENT) if a fatal condition of any file executes the ROLLBACK while a clause is active.
IDENTIFICATION DIVISION.
PROGRAM-ID. IT8PLAIN.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT RELF ASSIGN TO "it8relf.dat"
        ORGANIZATION IS RELATIVE
        ACCESS MODE IS RANDOM
        RELATIVE KEY IS RK
        FILE STATUS IS FS.
    SELECT PLAIN ASSIGN TO "it8plain.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS PS.
I-O-CONTROL.
    APPLY COMMIT ON RELF WS-COUNT.
DATA DIVISION.
FILE SECTION.
FD RELF.
01 RREC PIC X(10).
FD PLAIN.
01 PREC PIC X(4).
WORKING-STORAGE SECTION.
01 RK PIC 9(4).
01 FS PIC XX.
01 PS PIC XX.
01 WS-COUNT PIC 9(4) VALUE 0.
01 WS-COUNT-E PIC ZZZ9.
PROCEDURE DIVISION.
DECLARATIVES.
H SECTION.
    USE AFTER EXCEPTION PROCEDURE ON PLAIN.
H-P.
    DISPLAY "HANDLED PS=" PS
    RESUME AT NEXT STATEMENT.
END DECLARATIVES.
MAIN SECTION.
MAIN-P.
    OPEN OUTPUT RELF
    OPEN OUTPUT PLAIN
    MOVE 1 TO RK
    MOVE "AAAA" TO RREC
    WRITE RREC
    ADD 1 TO WS-COUNT
    COMMIT
    MOVE 2 TO RK
    MOVE "BBBB" TO RREC
    WRITE RREC
    ADD 1 TO WS-COUNT
    READ PLAIN
    MOVE WS-COUNT TO WS-COUNT-E
    DISPLAY "COUNT=" WS-COUNT-E
    CLOSE PLAIN
    CLOSE RELF
    OPEN INPUT RELF
    MOVE 2 TO RK
    READ RELF
        INVALID KEY DISPLAY "RECORD 2 ABSENT"
        NOT INVALID KEY DISPLAY "RECORD 2=" RREC
    END-READ
    CLOSE RELF
    STOP RUN.
