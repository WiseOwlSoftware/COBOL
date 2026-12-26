      *>--- conformance-case
      *> id: pb7032_indexed_invalid_key_and_use_85
      *> rules: [1985-GR-IX.1.3.5-2, 1985-GR-IX.1.3.5-L2.2,
      *>     1985-SR-IX.4.3.3-2, 1985-GR-IX.4.3.4-8, 1985-GR-IX.4.4.4-16,
      *>     1985-SR-IX.4.5.3-7, 1985-SR-IX.4.6.3-3, 1985-GR-IX.4.6.4-1,
      *>     1985-SR-IX.4.7.3-1, 1985-SR-IX.4.7.3-3, 1985-SR-IX.4.7.3-4,
      *>     1985-GR-IX.4.7.4-8, 1985-SR-IX.4.8.3-1, 1985-SR-IX.4.8.3-3,
      *>     1985-GR-IX.4.8.4-3, 1985-SR-IX.4.9.3-3, 1985-GR-IX.4.9.4-6,
      *>     1985-GR-IX.4.7.4-11, 1985-GR-IX.4.7.4-10,
      *>     1985-GR-IX.4.7.4-4, 1985-GR-IX.1.3.4-L2.5,
      *>    1985-FMT-IX.4.3.2, 1985-FMT-IX.4.6.2, 1985-FMT-IX.4.7.2, 1985-SR-IX.4.3.3-1, 1985-FMT-IX.4.5.2, 1985-GR-IX.4.5.4-1, 1985-FMT-IX.4.9.2, 1985-GR-IX.4.8.4-7,
      *>    1985-GR-IX.1.3.5-p1, 1985-GR-IV.4.4.2-L2.2,
      *>    1985-GR-IX.4.6.4-16, 1985-GR-IX.1.3.5-3,
      *>    1985-GR-III.2-p108, 1985-GR-IX.4.9.4-9, 1985-GR-IX.4.5.4-4,
      *>    1985-SR-IX.4.5.3-6]
      *> accept: [85]
      *> requires: [A.3-31, A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.1.3.5 (The Invalid Key Condition), GR2 and GRL2.2.
      *> One indexed file in dynamic access mode with an alternate key
      *> that allows no duplicates and one USE AFTER STANDARD EXCEPTION
      *> procedure, the only USE statement naming the file
      *> (§1985:IX.4.8.3 SR3). A statement with the INVALID KEY phrase
      *> hands the invalid key condition to that phrase and the
      *> procedure is not executed; without the phrase (allowed because
      *> the procedure applies: §1985:IX.4.5.3 SR7, IX.4.6.3 SR3,
      *> IX.4.9.3 SR3, IX.4.3.3 SR2, IX.4.7.3 SR3) the procedure runs
      *> and control returns to the next statement, the status not being
      *> critical (§1985:IX.4.8.4 GR6). A DELETE with the NOT INVALID
      *> KEY phrase alone runs the procedure and not the phrase
      *> (§1985:IX.4.3.4 GR8). A statement that does not meet
      *> the condition runs its NOT INVALID KEY imperative-statement.
      *> The procedure's paragraph is also performed from the main
      *> sequence, the one way another procedure may name it
      *> (§1985:IX.4.8.4 GR3). The I-O status after each statement
      *> (§1985:IX.4.4.4 GR16, IX.4.9.4 GR6) is 00 for success, 22
      *> for a repeated prime key and for a repeated alternate key
      *> without DUPLICATES, a REWRITE that would do so included
      *> (§1985:IX.1.3.4 GR3), 23 for a random READ of an absent record
      *> (§1985:IX.1.3.4 GR3); a DELETE, REWRITE or START that finds no
      *> record is the invalid key condition and only its class 2 is
      *> read. START (§1985:IX.4.7.4 GR4, GR2, GR12) positions the
      *> file on the prime key or, with a KEY phrase, on the key of the
      *> data item named; a KEY phrase item may be shorter than the key
      *> and starts where it starts (§1985:IX.4.7.3 SR4b), the longer
      *> operand then being cut on the right (§1985:IX.4.7.4 GR4):
      *> GREATER THAN "A" skips every key of "A" and finds B4. A START
      *> that finds no record leaves no valid next record
      *> (§1985:IX.4.7.4 GR8), so the READ NEXT after it is status 46
      *> (§1985:IX.1.3.4 GR5), a critical status: the procedure ends
      *> the run (§1985:IX.1.3.4). Each leg fails if control goes to the
      *> wrong place.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7032I02.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX-FILE ASSIGN TO "PB7032I2"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS F-KEY
               ALTERNATE RECORD KEY IS F-ALT
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  IX-FILE.
       01  F-REC.
           05  F-KEY        PIC X(2).
           05  F-K1         REDEFINES F-KEY PIC X.
           05  F-ALT        PIC X(2).
           05  F-DATA       PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-ST            PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       IX-USE SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX-FILE.
       IX-USE-PARA.
           DISPLAY "USE " WS-ST(1:1).
           IF WS-ST(1:1) = "4"
               DISPLAY "CRITICAL " WS-ST
               STOP RUN
           END-IF.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT IX-FILE.
           DISPLAY "OPEN OUT " WS-ST.
           PERFORM IX-USE-PARA.
           MOVE "A1" TO F-KEY.
           MOVE "11" TO F-ALT.
           MOVE "ONE1" TO F-DATA.
           WRITE F-REC
               INVALID KEY DISPLAY "W1 INVALID"
               NOT INVALID KEY DISPLAY "W1 OK " WS-ST
           END-WRITE.
           MOVE "A2" TO F-KEY.
           MOVE "12" TO F-ALT.
           MOVE "TWO2" TO F-DATA.
           WRITE F-REC
               INVALID KEY DISPLAY "W2 INVALID"
               NOT INVALID KEY DISPLAY "W2 OK " WS-ST
           END-WRITE.
           MOVE "B4" TO F-KEY.
           MOVE "14" TO F-ALT.
           MOVE "FOR4" TO F-DATA.
           WRITE F-REC
               INVALID DISPLAY "W4 INVALID"
               NOT INVALID DISPLAY "W4 OK " WS-ST
           END-WRITE.
           MOVE "A2" TO F-KEY.
           MOVE "19" TO F-ALT.
           MOVE "AGN2" TO F-DATA.
           WRITE F-REC
               INVALID KEY DISPLAY "W2 DUP " WS-ST
               NOT INVALID KEY DISPLAY "W2 DUP OK"
           END-WRITE.
           WRITE F-REC.
           DISPLAY "AFTER W2 " WS-ST.
           MOVE "A3" TO F-KEY.
           MOVE "11" TO F-ALT.
           MOVE "DUPA" TO F-DATA.
           WRITE F-REC
               INVALID KEY DISPLAY "WA DUP " WS-ST
               NOT INVALID KEY DISPLAY "WA DUP OK"
           END-WRITE.
           CLOSE IX-FILE.
           OPEN I-O IX-FILE.
           MOVE "A3" TO F-KEY.
           DELETE IX-FILE RECORD
               INVALID KEY DISPLAY "D3 INVALID " WS-ST(1:1)
               NOT INVALID KEY DISPLAY "D3 OK"
           END-DELETE.
           DELETE IX-FILE RECORD.
           DELETE IX-FILE RECORD
               NOT INVALID KEY DISPLAY "D3 NOT INVALID"
           END-DELETE.
           MOVE "A2" TO F-KEY.
           DELETE IX-FILE RECORD
               INVALID DISPLAY "D2 INVALID"
               NOT INVALID DISPLAY "D2 OK " WS-ST
           END-DELETE.
           READ IX-FILE
               INVALID KEY DISPLAY "R2 GONE " WS-ST
               NOT INVALID KEY DISPLAY "R2 " F-DATA
           END-READ.
           MOVE "A3" TO F-KEY.
           MOVE "13" TO F-ALT.
           MOVE "THR3" TO F-DATA.
           REWRITE F-REC
               INVALID KEY DISPLAY "RW3 INVALID " WS-ST(1:1)
               NOT INVALID KEY DISPLAY "RW3 OK"
           END-REWRITE.
           REWRITE F-REC.
           MOVE "B4" TO F-KEY.
           MOVE "14" TO F-ALT.
           MOVE "FORX" TO F-DATA.
           REWRITE F-REC
               INVALID DISPLAY "RW4 INVALID"
               NOT INVALID DISPLAY "RW4 OK " WS-ST
           END-REWRITE.
           MOVE "B4" TO F-KEY.
           READ IX-FILE
               INVALID DISPLAY "R4 INVALID"
               NOT INVALID DISPLAY "R4 " F-DATA
           END-READ.
           MOVE "B4" TO F-KEY.
           MOVE "11" TO F-ALT.
           MOVE "FORY" TO F-DATA.
           REWRITE F-REC
               INVALID KEY DISPLAY "RW4A INVALID " WS-ST
               NOT INVALID KEY DISPLAY "RW4A OK"
           END-REWRITE.
           MOVE "A3" TO F-KEY.
           READ IX-FILE RECORD.
           MOVE "A1" TO F-KEY.
           START IX-FILE KEY NOT LESS F-KEY
               INVALID DISPLAY "S1 INVALID"
               NOT INVALID DISPLAY "S1 OK " WS-ST
           END-START.
           READ IX-FILE NEXT RECORD
               END DISPLAY "N END"
               NOT END DISPLAY "N " F-KEY
           END-READ.
           READ IX-FILE NEXT RECORD
               END DISPLAY "N END"
               NOT END DISPLAY "N " F-KEY
           END-READ.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "N END " WS-ST
               NOT AT END DISPLAY "N " F-KEY
           END-READ.
           MOVE "B4" TO F-KEY.
           START IX-FILE
               INVALID KEY DISPLAY "S4 INVALID"
               NOT INVALID KEY DISPLAY "S4 OK"
           END-START.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " F-KEY
           END-READ.
           MOVE "14" TO F-ALT.
           START IX-FILE KEY GREATER OR EQUAL TO F-ALT
               INVALID KEY DISPLAY "SALT INVALID"
               NOT INVALID KEY DISPLAY "SALT OK"
           END-START.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " F-KEY
           END-READ.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "N END " WS-ST
               NOT AT END DISPLAY "N " F-KEY
           END-READ.
           MOVE "A3" TO F-KEY.
           START IX-FILE KEY IS GREATER THAN F-K1
               INVALID KEY DISPLAY "SK INVALID"
               NOT INVALID KEY DISPLAY "SK OK"
           END-START.
           READ IX-FILE NEXT RECORD
               AT END DISPLAY "N END"
               NOT AT END DISPLAY "N " F-KEY
           END-READ.
           MOVE "C9" TO F-KEY.
           START IX-FILE KEY IS EQUAL TO F-KEY
               INVALID KEY DISPLAY "S9 INVALID " WS-ST(1:1)
               NOT INVALID KEY DISPLAY "S9 OK"
           END-START.
           READ IX-FILE NEXT RECORD.
           DISPLAY "NOT REACHED".
           STOP RUN.
