*>--- conformance-case
*> id: write_optional_words_and_single_phrases
*> rules: [FMT-14.9.51.2, 2014-FMT-14.9.47.1]
*> accept: {from: 2014}
*> requires: [A.3-37, A.4.7, A.4.11]
*> source-format: free
*>---
*> §2023:14.9.51.2, the general format of the WRITE statement: ADVANCING, LINE,
*> LINES, AT and KEY are not underlined, so they are optional words; the two
*> END-OF-PAGE phrases, and the two INVALID KEY phrases, may be written in
*> either order and each without the other.
*> P has pages of three lines and no footing area. LINAGE-COUNTER is 1 after
*> the OPEN statement; AFTER 1 makes it 2, and AFTER N with N = 1 makes it 3:
*> no end of page. AFTER 2 does not fit the page: the end-of-page condition.
*> The last WRITE to P has the LOCK phrase and then the two END-OF-PAGE phrases
*> in one statement; its line is on the new page, which has room for it.
*> X is indexed. Its first record is written; the second and the third have a
*> key that is there: the invalid key condition.
*> Fails if a form is refused or the wrong phrase is executed.
IDENTIFICATION DIVISION.
PROGRAM-ID. WRFORMS.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT P ASSIGN TO "wrforms-p.dat" ORGANIZATION IS SEQUENTIAL
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
    SELECT X ASSIGN TO "wrforms-x.dat" ORGANIZATION IS INDEXED
        ACCESS MODE IS RANDOM RECORD KEY IS X-K
        SHARING WITH ALL OTHER LOCK MODE IS MANUAL.
DATA DIVISION.
FILE SECTION.
FD P LINAGE IS 3 LINES.
01 P-REC PIC X(4).
FD X.
01 X-REC.
   05 X-K PIC X.
   05 X-D PIC X.
WORKING-STORAGE SECTION.
01 N PIC 9 VALUE 1.
01 E PIC 9.
01 E-X REDEFINES E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    OPEN OUTPUT P
    MOVE "LINE" TO P-REC
    WRITE P-REC AFTER 1
    MOVE LINAGE-COUNTER TO E
    DISPLAY "AFTER 1: " E-X
    WRITE P-REC AFTER N
        NOT END-OF-PAGE DISPLAY "AFTER N: NOT END OF PAGE"
        END-OF-PAGE DISPLAY "AFTER N: END OF PAGE"
    END-WRITE
    WRITE P-REC AFTER ADVANCING 2
        NOT EOP DISPLAY "AFTER 2: NOT END OF PAGE"
        END-OF-PAGE DISPLAY "AFTER 2: END OF PAGE"
    END-WRITE
    WRITE P-REC AFTER 1 WITH NO LOCK
        AT END-OF-PAGE DISPLAY "LOCK PHRASE: END OF PAGE"
        NOT AT END-OF-PAGE DISPLAY "LOCK PHRASE: NOT END OF PAGE"
    END-WRITE
    CLOSE P
    OPEN OUTPUT X
    MOVE "1a" TO X-REC
    WRITE X-REC RETRY 2 TIMES
        NOT INVALID DISPLAY "FIRST: WRITTEN"
    END-WRITE
    MOVE "1b" TO X-REC
    WRITE X-REC RETRY FOR 1 SECONDS WITH LOCK
        INVALID DISPLAY "SECOND: INVALID KEY"
    END-WRITE
    MOVE "1c" TO X-REC
    WRITE X-REC NO LOCK
        NOT INVALID DISPLAY "THIRD: WRITTEN"
        INVALID DISPLAY "THIRD: INVALID KEY"
    END-WRITE
    CLOSE X
    STOP RUN.
