*>--- conformance-case
*> id: pb7903_item8_rollback_restores_open_state
*> rules: [GR-14.6.13.1.3-8, GR-14.9.36.4-3, GR-9.1.15-p8]
*> accept: {from: 2023}
*> requires: [A.3-6, A.4.3]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7903 - ISO 14.6.13.1.3 item 8, checking not enabled: "if there is a fatal exception condition for a file subject to
*> an active APPLY COMMIT clause, then a ROLLBACK statement is executed unconditionally." That is the ROLLBACK statement, so ISO
*> 14.9.36.4 GR3 restores whether each file is open. F and G are created and committed closed, F is then opened INPUT and G is
*> opened INPUT and committed.
*> Leg 1: G is closed and a WRITE of F, open INPUT, is 48 (fatal, ISO 9.1.13.7 item 8). Its ROLLBACK closes F, opened since the
*>   COMMIT, and opens G again: OPEN INPUT F is 00 (41 had it stayed open) and READ G delivers its record.
*> Leg 2: a WRITE of G, open INPUT since before the COMMIT, is 48: G stays open and its next READ is the at end condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903T.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7903tf.dat" FILE STATUS IS SF.
           SELECT G ASSIGN TO "pb7903tg.dat"
               ORGANIZATION IS RELATIVE FILE STATUS IS SG.
       I-O-CONTROL.
           APPLY COMMIT ON F G.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FREC PIC X(4).
       FD G.
       01 GREC PIC X(4).
       WORKING-STORAGE SECTION.
       01 SF PIC XX.
       01 SG PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION ON F G.
       H-P.
           DISPLAY "DECLARATIVE F=" SF " G=" SG.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "F001" TO FREC
           WRITE FREC
           CLOSE F
           OPEN OUTPUT G
           MOVE "G001" TO GREC
           WRITE GREC
           CLOSE G
           OPEN INPUT G
           COMMIT
           OPEN INPUT F
           CLOSE G
           WRITE FREC
           OPEN INPUT F
           DISPLAY "OPEN F " SF
           READ G
           DISPLAY "READ G " GREC " " SG
           CLOSE F
           COMMIT
           WRITE GREC
           READ G
               AT END DISPLAY "AT END G " SG
               NOT AT END DISPLAY "READ G " GREC
           END-READ
           CLOSE G
           STOP RUN.
