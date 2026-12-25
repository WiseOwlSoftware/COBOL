*>--- conformance-case
*> id: pb7903_rollback_reopens_linage_file
*> rules: [GR-14.9.36.4-3, GR-13.18.34.4-7, GR-14.9.51.4-26]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-37, A.3-37-line, A.4.3, A.4.11]
*> source-format: free
*>---
*> kb/Work PB7903 - a file with a LINAGE clause, open OUTPUT at the COMMIT and closed after it. ISO 14.9.36.4 GR3 restores the
*> file "to the state they were in at the execution of the last COMMIT statement", so it is open again on the logical page it
*> had: LINAGE-COUNTER is the COMMIT's, not the 1 of a new page that an OPEN OUTPUT sets (ISO 13.18.34.4 GR7 d).
*> The page is 5 lines: one top margin line (13.18.34.4 GR4) and a body of 4, whose last line no WRITE reaches. W1 AFTER 1 puts AAAA on body line 2, physical
*> line 3, and the counter at 2. After the COMMIT, W2 and the CLOSE; the ROLLBACK; W3 AFTER 1 puts CCCC on body line 3,
*> physical line 4, the counter at 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903L2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "pb7903lg.txt"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS.
           SELECT R ASSIGN TO "pb7903lg.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS RS.
       I-O-CONTROL.
           APPLY COMMIT ON P.
       DATA DIVISION.
       FILE SECTION.
       FD P LINAGE IS 4 LINES LINES AT TOP 1.
       01 PREC PIC X(4).
       FD R.
       01 RREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 RS PIC XX.
       01 LC PIC 99.
       01 LC-E PIC Z9.
       01 N PIC 99 VALUE 0.
       01 N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT P
           MOVE "AAAA" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           COMMIT
           MOVE "BBBB" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           CLOSE P
           ROLLBACK
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "ROLLBACK LC=" LC-E
           MOVE "CCCC" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "W3 FS=" FS " LC=" LC-E
           CLOSE P
           COMMIT
           OPEN INPUT R
           PERFORM UNTIL RS NOT = "00"
               READ R
                   AT END CONTINUE
                   NOT AT END
                       ADD 1 TO N
                       MOVE N TO N-E
                       DISPLAY "R" N-E "=[" RREC "]"
               END-READ
           END-PERFORM
           CLOSE R
           STOP RUN.
