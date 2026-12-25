      *>--- conformance-case
      *> id: SR-8_5_1_11_3-p1-b
      *> rules: [SR-8.5.1.11.3-p1]
      *> accept: {from: 2023}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.11.3. Further operations on dynamic-length items.
      *> An output test: the program must translate and run at 2023 and
      *> DISPLAY exactly the lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DLF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "dl2.dat".
           SELECT SF ASSIGN TO "dl2s.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR PIC X(8).
       SD SF.
       01 SR PIC X(4).
       WORKING-STORAGE SECTION.
       01 D PIC X DYNAMIC LENGTH LIMIT 40.
       01 GT.
          05 C1 PIC 9 VALUE 1.
          05 T OCCURS DYNAMIC CAPACITY IN C FROM 1
             ASCENDING KEY TK INDEXED BY IX.
             10 TK PIC 9.
             10 TV PIC X(3).
       01 DT PIC X DYNAMIC LENGTH LIMIT 40.
       01 I PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "rec1" TO D
           OPEN OUTPUT F WRITE FR FROM D CLOSE F
           MOVE "zz" TO D
           OPEN INPUT F READ F INTO D END-READ CLOSE F
           DISPLAY "1[" D "]".
           SORT SF ASCENDING KEY SR INPUT PROCEDURE INP
              OUTPUT PROCEDURE OUTP.
           MOVE 3 TO TK(1) MOVE "ccc" TO TV(1)
           MOVE 1 TO TK(2) MOVE "aaa" TO TV(2)
           MOVE 2 TO TK(3) MOVE "bbb" TO TV(3)
           SORT T
           DISPLAY "3[" TV(1) TV(2) TV(3) "]".
           SEARCH ALL T AT END DISPLAY "4 BAD"
              WHEN TK(IX) = 2 DISPLAY "4[" TV(IX) "]" END-SEARCH
           SET IX TO 1
           SEARCH T AT END DISPLAY "5 END"
              WHEN TV(IX) = "zzz" DISPLAY "5 BAD" END-SEARCH
           ADD 5 TO TK(4)
           IF C = 4 DISPLAY "6 OK" ELSE DISPLAY "6 BAD".
           MOVE SPACES TO TV(4)
           INSPECT TV(4) REPLACING ALL " " BY "q"
           DISPLAY "7[" TV(4) "]".
           MOVE SPACES TO DT
           ACCEPT DT FROM DATE YYYYMMDD
           IF FUNCTION LENGTH(DT) = 8 AND DT IS NUMERIC
              DISPLAY "8 OK" ELSE DISPLAY "8 BAD".
           STOP RUN.
       INP.
           MOVE "bb" TO D RELEASE SR FROM D
           MOVE "aa" TO D RELEASE SR FROM D.
       OUTP.
           PERFORM 2 TIMES
              RETURN SF INTO D AT END DISPLAY "2 BAD" END-RETURN
              DISPLAY "2[" D "]"
           END-PERFORM.
