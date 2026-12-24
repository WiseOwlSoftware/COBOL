*>--- conformance-case
*> id: pb9242_when_open_mode_enables_its_own_mode
*> rules: [GR-14.9.28.4-14, GR-14.9.28.4-17, GR-14.9.49.4-6]
*> accept: {from: 2023}
*> requires: [A.3-32, A.3-34, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: that a WHEN phrase naming an open mode needs no TURN directive is a determination
*> (D-PERFORM-WHEN-FILE-ENABLES), and execution after the fatal status 47 without checking is implementor-defined
*> (§2023:14.6.13.1.3 GR8).
*>
*> The conditions of a file in the mode a WHEN phrase names, and no others, are enabled by that phrase
*> (kb/Work PB9242).
*>
*> THE RULES:
*>  §2023:14.9.28.4 GR17 - "The rules for determining a match are specified in General rules 3a to 3g of the USE
*>    statement"; §2023:14.9.49.4 GR6 b) to e) - a mode's procedure is that of "any file open in the input mode or
*>    in the process of being opened in the input mode", and the same for the other modes.
*>  §2023:14.9.28.4 GR14 - WHEN OTHER processes "only those exception conditions that are enabled at the point
*>    at which they are detected".
*>
*> THE MATRIX: F, empty, is opened in each of the four modes and read under a phrase for each of the four. The
*> READ ends with 10 on a file open INPUT or I-O and with 47 on one open OUTPUT or EXTEND
*> (§2023:9.1.13.7 GR7). The line "file mode/phrase mode": where the two are the same, the phrase runs and
*> resumes after the READ; elsewhere the USE procedure of F runs and execution continues after the READ.
*>  P: OPEN INPUT of a file that does not exist, status 35, under OUTPUT and WHEN OTHER: the file is being opened
*>    in the input mode, so the USE procedure runs. Q: the same under INPUT: the phrase runs.
*>  R: the inner phrase names OUTPUT, the outer one INPUT: the condition of F, open INPUT, is the outer one's.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB9242B.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT F ASSIGN TO "pb9242bf.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS F-ST.
    SELECT N ASSIGN TO "pb9242bn.dat"
        ORGANIZATION IS SEQUENTIAL
        FILE STATUS IS N-ST.
DATA DIVISION.
FILE SECTION.
FD F.
01 F-REC PIC X(4).
FD N.
01 N-REC PIC X(4).
WORKING-STORAGE SECTION.
01 F-ST PIC XX.
01 N-ST PIC XX.
PROCEDURE DIVISION.
DECLARATIVES.
D-F SECTION.
    USE AFTER ERROR PROCEDURE ON F.
D-F-P.
    DISPLAY "USE " F-ST.
D-N SECTION.
    USE AFTER ERROR PROCEDURE ON N.
D-N-P.
    DISPLAY "USE " N-ST.
END DECLARATIVES.
MAIN SECTION.
M.
    OPEN OUTPUT F
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "INPUT/INPUT AFTER " F-ST
    WHEN EXCEPTION INPUT
        DISPLAY "INPUT/INPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "INPUT/INPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "INPUT/OUTPUT AFTER " F-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "INPUT/OUTPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "INPUT/OUTPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "INPUT/I-O AFTER " F-ST
    WHEN EXCEPTION I-O
        DISPLAY "INPUT/I-O WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "INPUT/I-O OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN INPUT F
    PERFORM
        READ F
        DISPLAY "INPUT/EXTEND AFTER " F-ST
    WHEN EXCEPTION EXTEND
        DISPLAY "INPUT/EXTEND WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "INPUT/EXTEND OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN OUTPUT F
    PERFORM
        READ F
        DISPLAY "OUTPUT/INPUT AFTER " F-ST
    WHEN EXCEPTION INPUT
        DISPLAY "OUTPUT/INPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "OUTPUT/INPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN OUTPUT F
    PERFORM
        READ F
        DISPLAY "OUTPUT/OUTPUT AFTER " F-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "OUTPUT/OUTPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "OUTPUT/OUTPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN OUTPUT F
    PERFORM
        READ F
        DISPLAY "OUTPUT/I-O AFTER " F-ST
    WHEN EXCEPTION I-O
        DISPLAY "OUTPUT/I-O WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "OUTPUT/I-O OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN OUTPUT F
    PERFORM
        READ F
        DISPLAY "OUTPUT/EXTEND AFTER " F-ST
    WHEN EXCEPTION EXTEND
        DISPLAY "OUTPUT/EXTEND WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "OUTPUT/EXTEND OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN I-O F
    PERFORM
        READ F
        DISPLAY "I-O/INPUT AFTER " F-ST
    WHEN EXCEPTION INPUT
        DISPLAY "I-O/INPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "I-O/INPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN I-O F
    PERFORM
        READ F
        DISPLAY "I-O/OUTPUT AFTER " F-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "I-O/OUTPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "I-O/OUTPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN I-O F
    PERFORM
        READ F
        DISPLAY "I-O/I-O AFTER " F-ST
    WHEN EXCEPTION I-O
        DISPLAY "I-O/I-O WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "I-O/I-O OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN I-O F
    PERFORM
        READ F
        DISPLAY "I-O/EXTEND AFTER " F-ST
    WHEN EXCEPTION EXTEND
        DISPLAY "I-O/EXTEND WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "I-O/EXTEND OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN EXTEND F
    PERFORM
        READ F
        DISPLAY "EXTEND/INPUT AFTER " F-ST
    WHEN EXCEPTION INPUT
        DISPLAY "EXTEND/INPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "EXTEND/INPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN EXTEND F
    PERFORM
        READ F
        DISPLAY "EXTEND/OUTPUT AFTER " F-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "EXTEND/OUTPUT WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "EXTEND/OUTPUT OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN EXTEND F
    PERFORM
        READ F
        DISPLAY "EXTEND/I-O AFTER " F-ST
    WHEN EXCEPTION I-O
        DISPLAY "EXTEND/I-O WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "EXTEND/I-O OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN EXTEND F
    PERFORM
        READ F
        DISPLAY "EXTEND/EXTEND AFTER " F-ST
    WHEN EXCEPTION EXTEND
        DISPLAY "EXTEND/EXTEND WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "EXTEND/EXTEND OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    CLOSE F
    OPEN OUTPUT F
    CLOSE F
    PERFORM
        OPEN INPUT N
        DISPLAY "P AFTER " N-ST
    WHEN EXCEPTION OUTPUT
        DISPLAY "P WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "P OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    PERFORM
        OPEN INPUT N
        DISPLAY "Q AFTER " N-ST
    WHEN EXCEPTION INPUT
        DISPLAY "Q WHEN"
        RESUME NEXT STATEMENT
    WHEN OTHER
        DISPLAY "Q OTHER"
        RESUME NEXT STATEMENT
    END-PERFORM
    OPEN INPUT F
    PERFORM
        PERFORM
            READ F
            DISPLAY "R AFTER " F-ST
        WHEN EXCEPTION OUTPUT
            DISPLAY "R INNER"
        END-PERFORM
    WHEN EXCEPTION INPUT
        DISPLAY "R OUTER"
    WHEN OTHER
        DISPLAY "R OTHER"
    END-PERFORM
    CLOSE F
    STOP RUN.
END PROGRAM PB9242B.
