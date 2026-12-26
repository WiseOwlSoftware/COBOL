      *>--- conformance-case
      *> id: pb7032_relative_invalid_key_and_use_85
      *> rules: [1985-GR-VIII.1.3.5-2, 1985-GR-VIII.1.3.5-L2.2,
      *>    1985-SR-VIII.2.4.3-5, 1985-SR-VIII.4.3.3-2,
      *>    1985-GR-VIII.4.3.4-8, 1985-GR-VIII.4.4.4-16,
      *>    1985-SR-VIII.4.5.3-3, 1985-SR-VIII.4.5.3-5,
      *>    1985-SR-VIII.4.6.3-4, 1985-GR-VIII.4.6.4-1,
      *>    1985-SR-VIII.4.7.3-1, 1985-SR-VIII.4.7.3-3,
      *>    1985-GR-VIII.4.7.4-8, 1985-SR-VIII.4.8.3-1,
      *>    1985-SR-VIII.4.9.3-3, 1985-GR-VIII.4.9.4-6,
      *>    2014-FMT-14.9.47.1, 2014-GR-14.9.37.3-9, 2014-FMT-14.9.29.1,
      *>    2014-FMT-14.9.33.1, 2014-FMT-14.9.9.1,
      *>    1985-GR-VIII.1.3.4-L2.5, 1985-GR-VIII.4.4.4-4,
      *>    1985-GR-VIII.4.6.4-13, 1985-FMT-VIII.4.7.2,
      *>    2014-GR-14.9.33.3-18, 2002-GR-14.8.33.3-18,
      *>    2014-GR-14.9.9.3-11, 2002-FMT-14.8.9.1, 2002-GR-14.8.9.3-11,
      *>    2002-FMT-14.8.29.1, 2002-FMT-14.8.33.1, 2002-FMT-14.8.47.1,
      *>    1985-FMT-VIII.4.3.2, 1985-FMT-VIII.4.6.2,
      *>    1985-FMT-VIII.4.8.2, 1985-FMT-VIII.4.5.2,
      *>    1985-FMT-VIII.4.9.2, 1985-GR-VIII.4.8.4-5, 2002-GR-9.1.12.6-3, 2014-GR-9.1.12.6-3, 1985-SR-VIII.4.3.3-1, 1985-SR-VIII.4.6.3-3, 1985-GR-VIII.4.8.4-7,
      *>    1985-GR-VIII.1.3.5-L2.1,
      *>    2014-GR-9.1.13-2,
      *>    2002-GR-9.1.13-2,
      *>    2014-GR-9.1.13-3,
      *>    2002-GR-9.1.13-3, 1985-GR-VIII.4.8.4-6]
      *> accept: [85, 2002, 2014]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.1.3.5 (The Invalid Key Condition), GR2 and GRL2.2.
      *> One relative file in dynamic access mode, with a USE AFTER
      *> STANDARD ERROR procedure. A statement with the INVALID KEY
      *> phrase hands the invalid key condition to that phrase and the
      *> USE procedure is not executed; the same statement without the
      *> phrase runs the procedure (§1985:VIII.4.5.3 SR5, VIII.4.6.3
      *> SR4, VIII.4.9.3 SR3, VIII.4.3.3 SR2, VIII.4.7.3 SR3 allow the
      *> omission only because the procedure applies) and control
      *> returns to the next statement, the status not being critical
      *> (§1985:VIII.4.8.4 GR6). A DELETE with the NOT INVALID KEY
      *> phrase alone runs the procedure and not the phrase
      *> (§1985:VIII.4.3.4 GR8). A statement that does not meet the
      *> condition runs its NOT INVALID KEY imperative-statement.
      *> The I-O status is read after each statement
      *> (§1985:VIII.4.4.4 GR16, VIII.4.9.4 GR6): 00 for success, 22
      *> for a second record of one number (§1985:VIII.1.3.4 GR3), 23
      *> for a random READ of an absent record (§1985:VIII.1.3.4
      *> (3)b); a DELETE, REWRITE or START that finds no record is the
      *> invalid key condition and only its class 2 is read. START
      *> (§1985:VIII.4.7.4 GR4, GR2) positions the file; a START that
      *> finds no record leaves no valid next record
      *> (§1985:VIII.4.7.4 GR8), so the READ NEXT after it is a
      *> logic error, status 46 (§1985:VIII.1.3.4 GR5), a critical
      *> status: the USE procedure ends the run (§1985:VIII.1.3.4), the
      *> one action every implementor leaves portable.
      *> Each leg fails if control goes to the wrong place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032R02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-FILE ASSIGN TO "PB7032R2"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS WS-K
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-FILE.
       01  REL-REC          PIC X(6).
       WORKING-STORAGE SECTION.
       01  WS-ST            PIC XX.
       01  WS-K             PIC 9(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       REL-USE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE REL-FILE.
       REL-USE-PARA.
           DISPLAY "USE " WS-ST(1:1).
           IF WS-ST(1:1) = "4"
               DISPLAY "CRITICAL " WS-ST
               STOP RUN
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT REL-FILE.
           DISPLAY "OPEN OUT " WS-ST.
           MOVE 1 TO WS-K.
           MOVE "ONE111" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY DISPLAY "W1 OK " WS-ST
           END-WRITE.
           MOVE 2 TO WS-K.
           MOVE "TWO222" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY DISPLAY "W2 OK " WS-ST
           END-WRITE.
           MOVE 4 TO WS-K.
           MOVE "FOUR44" TO REL-REC.
           WRITE REL-REC
               INVALID DISPLAY "W4 INVALID"
               NOT INVALID DISPLAY "W4 OK " WS-ST
           END-WRITE.
           MOVE 2 TO WS-K.
           MOVE "AGAIN2" TO REL-REC.
           WRITE REL-REC
               INVALID KEY DISPLAY "W2 DUP " WS-ST
               NOT INVALID KEY DISPLAY "W2 DUP OK"
           END-WRITE.
           WRITE REL-REC.
           DISPLAY "AFTER W2 " WS-ST.
           CLOSE REL-FILE.
           OPEN I-O REL-FILE.
           MOVE 3 TO WS-K.
           DELETE REL-FILE RECORD
               INVALID KEY DISPLAY "D3 INVALID " WS-ST(1:1)
               NOT INVALID KEY DISPLAY "D3 OK"
           END-DELETE.
           DELETE REL-FILE RECORD.
           DELETE REL-FILE RECORD
               NOT INVALID KEY DISPLAY "D3 NOT INVALID"
           END-DELETE.
           MOVE 2 TO WS-K.
           DELETE REL-FILE RECORD
               INVALID DISPLAY "D2 INVALID"
               NOT INVALID DISPLAY "D2 OK " WS-ST
           END-DELETE.
           READ REL-FILE
               INVALID KEY DISPLAY "R2 GONE " WS-ST
               NOT INVALID KEY DISPLAY "R2 " REL-REC
           END-READ.
           MOVE 3 TO WS-K.
           MOVE "THREE3" TO REL-REC.
           REWRITE REL-REC
               INVALID KEY DISPLAY "RW3 INVALID " WS-ST(1:1)
               NOT INVALID KEY DISPLAY "RW3 OK"
           END-REWRITE.
           REWRITE REL-REC.
           MOVE 4 TO WS-K.
           MOVE "FOURXX" TO REL-REC.
           REWRITE REL-REC
               INVALID DISPLAY "RW4 INVALID"
               NOT INVALID DISPLAY "RW4 OK " WS-ST
           END-REWRITE.
           READ REL-FILE
               INVALID DISPLAY "R4 INVALID"
               NOT INVALID DISPLAY "R4 " REL-REC
           END-READ.
           MOVE 3 TO WS-K.
           READ REL-FILE RECORD.
           MOVE 1 TO WS-K.
           START REL-FILE KEY NOT LESS WS-K
               INVALID DISPLAY "S1 INVALID"
               NOT INVALID DISPLAY "S1 OK " WS-ST
           END-START.
           READ REL-FILE NEXT RECORD
               END DISPLAY "N END"
               NOT END DISPLAY "N " REL-REC
           END-READ.
           READ REL-FILE NEXT RECORD
               END DISPLAY "N END"
               NOT END DISPLAY "N " REL-REC
           END-READ.
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "N END " WS-ST
               NOT AT END DISPLAY "N " REL-REC
           END-READ.
           MOVE 4 TO WS-K.
           START REL-FILE
               INVALID KEY DISPLAY "S4 INVALID"
               NOT INVALID KEY DISPLAY "S4 OK"
           END-START.
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " REL-REC
           END-READ.
           MOVE 3 TO WS-K.
           START REL-FILE KEY GREATER OR EQUAL WS-K
               INVALID KEY DISPLAY "S3 INVALID"
               NOT INVALID KEY DISPLAY "S3 OK"
           END-START.
           READ REL-FILE NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " REL-REC
           END-READ.
           MOVE 5 TO WS-K.
           START REL-FILE KEY IS EQUAL TO WS-K
               INVALID KEY DISPLAY "S5 INVALID " WS-ST(1:1)
               NOT INVALID KEY DISPLAY "S5 OK"
           END-START.
           READ REL-FILE NEXT RECORD.
           DISPLAY "NOT REACHED".
           STOP RUN.
