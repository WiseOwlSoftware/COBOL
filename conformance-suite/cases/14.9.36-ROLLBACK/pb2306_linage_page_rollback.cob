*>--- conformance-case
*> id: pb2306_linage_page_rollback
*> rules: [GR-14.9.36.4-3, GR-9.1.18.2-p1, GR-13.18.34.4-4, GR-13.18.34.4-7, GR-14.9.51.4-26]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-37, A.3-37-line, A.4.3, A.4.11]
*> source-format: free
*>---
*> kb/Work PB2306 - a LINAGE file under an APPLY COMMIT clause: a ROLLBACK restores its logical page with its records.
*> ISO 9.1.18.2: "Apart from sort-merge files and report writer files, any type of file on a mass storage device may be
*> specified" (cite.py: OK §2023:9.1.18.2). ISO 14.9.36.4 GR3: files referenced in active APPLY COMMIT clauses "are
*> restored to the state they were in at the execution of the last COMMIT statement" (OK §2023:14.9.36.4 GR3). The
*> file's state includes where its device stands on the logical page, which LINAGE-COUNTER reports (13.18.34.4 GR7, OK
*> §2023:13.18.34.4 GR7): docs/rearchitecture/DESIGN-runtime-library.md 2.2.2.7 restores the page from the snapshot the
*> last COMMIT took, since the bytes it describes are the ones the truncation kept.
*> THE PAGE: LINAGE 4 LINES AT TOP 1, so a logical page is 5 lines (GR1): line 1 the top margin (GR4, OK
*> §2023:13.18.34.4 GR4), lines 2-5 the body. OPEN OUTPUT puts the counter at 1 (GR7 d).
*>   W1 AFTER 1: the margin reaches the medium (physical line 1), the counter goes 1 -> 2 and AAAA is on body line 2 =
*>       physical line 3. COMMIT.
*>   W2 AFTER 1: counter 3, BBBB on physical line 4.
*>   W3 AFTER 2: counter 5 is past the page body: 14.9.51.4 GR26 a), "the device is repositioned to the first line that
*>       may be written on the next logical page" (OK §2023:14.9.51.4 GR26), counter 1, CCCC on page 2.
*>   ROLLBACK: the file holds what the COMMIT kept (two margin-and-body line ends and AAAA) and the counter is the 2 the
*>       COMMIT saw - not W3's 1, nor a fresh page's.
*>   W4 AFTER 1: from that page state, counter 3 and DDDD on physical line 4, where BBBB was.
*> Read back as LINE SEQUENTIAL (after a COMMIT ends the transaction's hold): blank, blank, AAAA, DDDD. A ROLLBACK that
*> restored the bytes but not the page would put DDDD on page 2 (counter 2 from W3's 1) or overprint; one that restored
*> neither would keep BBBB and CCCC. No WRITE stops on the last line of the body, where GR26 a) and b) do not agree.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2306LR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "pb2306lr.txt"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT R ASSIGN TO "pb2306lr.txt"
               ORGANIZATION IS LINE SEQUENTIAL
               FILE STATUS IS RS.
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
       01 N PIC 99 VALUE 0.
01  LC-E PIC Z9.
01  N-E PIC Z9.
       PROCEDURE DIVISION.
           OPEN OUTPUT P
           MOVE "AAAA" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "W1 FS=" FS " LC=" LC-E
           COMMIT
           MOVE "BBBB" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "W2 FS=" FS " LC=" LC-E
           MOVE "CCCC" TO PREC
           WRITE PREC AFTER ADVANCING 2 LINES
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "W3 FS=" FS " LC=" LC-E
           ROLLBACK
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "ROLLBACK LC=" LC-E
           MOVE "DDDD" TO PREC
           WRITE PREC AFTER ADVANCING 1 LINE
           MOVE LINAGE-COUNTER TO LC
           MOVE LC TO LC-E
           DISPLAY "W4 FS=" FS " LC=" LC-E
           CLOSE P
           COMMIT
           OPEN INPUT R
           DISPLAY "OPEN R=" RS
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
