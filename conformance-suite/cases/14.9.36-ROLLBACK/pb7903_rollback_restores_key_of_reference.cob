*>--- conformance-case
*> id: pb7903_rollback_restores_key_of_reference
*> rules: [GR-14.9.36.4-3, GR-9.1.18.4-p1]
*> accept: {from: 2023}
*> requires: [A.3-6, A.3-32, A.4.3]
*> source-format: free
*>---
*> kb/Work PB7903 - an INDEXED file open I-O at the COMMIT, positioned by a START on its alternate record key, closed after the
*> COMMIT. ISO 14.9.36.4 GR3 restores it to its state at the COMMIT: open again, with the file position indicator and the key of
*> reference it had (docs/conformance/5/A.4.3.md), so READ NEXT delivers the records in the order of the alternate key from the
*> one the START selected, and not in prime key order from the first.
*> Prime keys 1 2 3 4 carry alternate keys D C B A. START EQUAL "B" selects prime 3; after the COMMIT, READ NEXT delivers 3 and
*> the CLOSE follows; after the ROLLBACK, READ NEXT delivers 3, 2, 1.
*> The same for a RELATIVE file positioned on record 3 by START.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7903K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "pb7903kx.dat"
               ORGANIZATION IS INDEXED ACCESS MODE IS DYNAMIC
               RECORD KEY IS XK ALTERNATE RECORD KEY IS XA
               FILE STATUS IS SX.
           SELECT R ASSIGN TO "pb7903kr.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK FILE STATUS IS SR.
       I-O-CONTROL.
           APPLY COMMIT ON X R.
       DATA DIVISION.
       FILE SECTION.
       FD X.
       01 XREC.
          05 XK PIC X.
          05 XA PIC X.
       FD R.
       01 RREC PIC X(2).
       WORKING-STORAGE SECTION.
       01 SX PIC XX.
       01 SR PIC XX.
       01 RK PIC 9(4).
       01 LETTERS PIC X(4) VALUE "DCBA".
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT X
           OPEN OUTPUT R
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 4
               MOVE I TO XK
               MOVE LETTERS(I:1) TO XA
               MOVE XREC TO RREC
               WRITE XREC
               MOVE I TO RK
               WRITE RREC
           END-PERFORM
           CLOSE X
           CLOSE R
           OPEN I-O X
           OPEN I-O R
           MOVE "B" TO XA
           START X KEY IS EQUAL TO XA
           MOVE 3 TO RK
           START R KEY IS EQUAL TO RK
           COMMIT
           PERFORM NEXT-OF-EACH
           CLOSE X
           CLOSE R
           ROLLBACK
           DISPLAY "ROLLBACK"
           PERFORM NEXT-OF-EACH 3 TIMES
           CLOSE X
           CLOSE R
           STOP RUN.
       NEXT-OF-EACH.
           READ X NEXT RECORD
               AT END DISPLAY "X AT END"
               NOT AT END DISPLAY "X " XREC " " SX
           END-READ
           READ R NEXT RECORD
               AT END DISPLAY "R AT END"
               NOT AT END DISPLAY "R " RREC " " SR
           END-READ.
