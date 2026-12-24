*>--- conformance-case
*> id: pb5672-write-retry-before-lock-after-end-of-page
*> rules: [2002-FMT-14.8.47.1, 2014-FMT-14.9.47.1, FMT-14.9.51.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB5672 - Format 1 of the WRITE statement prints the retry-phrase and the WITH LOCK phrase side by side in every edition
*> that has them: after the END-OF-PAGE phrases in 2002 (§2002:14.8.47.1), before them in 2014 and 2023 (§2014:14.9.47.1,
*> §2023:14.9.51.2). RETRY before them with WITH LOCK after them
*> is the order of no edition, so the statement is refused at each; 1985 has neither phrase.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB5672N1.
ENVIRONMENT DIVISION.
INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT LPF ASSIGN TO "pb5672n1.prt" ORGANIZATION SEQUENTIAL.
DATA DIVISION.
FILE SECTION.
FD LPF LINAGE IS 4 LINES.
01 P-REC PIC X(4).
PROCEDURE DIVISION.
MAIN.
    OPEN OUTPUT LPF
    MOVE "AAAA" TO P-REC
    WRITE P-REC AFTER ADVANCING 1 LINE
        RETRY 2 TIMES
        AT END-OF-PAGE CONTINUE
        WITH LOCK
    END-WRITE
    CLOSE LPF
    STOP RUN.
