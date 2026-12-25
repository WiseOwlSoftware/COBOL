      *>--- conformance-case
      *> id: SR-14_5_3_2-p1
      *> rules: [SR-14.5.3.2-p1]
      *> accept: {from: 2023}
      *> requires: [A.3-31, A.3-32, A.3-35, A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.5.3.2 (Scope of statements). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2023 new-07 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T12.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "t12.dat"
               ORGANIZATION INDEXED ACCESS DYNAMIC
               RECORD KEY K.
           SELECT S ASSIGN TO "t12s.dat".
           SELECT P ASSIGN TO "t12p.dat"
               ORGANIZATION LINE SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R. 05 K PIC X. 05 V PIC X.
       SD S.
       01 SR PIC 9.
       FD P LINAGE 10 LINES.
       01 PR PIC X.
       WORKING-STORAGE SECTION.
       01 A PIC 9 VALUE 9.
       01 B PIC 9 VALUE 9.
       01 X PIC X(2) VALUE "AB".
       01 Y PIC X.
       01 I PIC 9 VALUE 1.
       01 TB. 05 T PIC 9 OCCURS 3 INDEXED BY J VALUE 1.
       PROCEDURE DIVISION.
           ADD 5 TO A ON SIZE ERROR
               COMPUTE B = B + 5 ON SIZE ERROR
                   DISPLAY "A1" END-COMPUTE
               SUBTRACT 1 FROM B NOT ON SIZE ERROR
                   DISPLAY "A2" END-SUBTRACT
               MULTIPLY 9 BY B ON SIZE ERROR DISPLAY "A3"
                   END-MULTIPLY
               DIVIDE 0 INTO B ON SIZE ERROR DISPLAY "A4"
                   END-DIVIDE
               STRING "XYZ" DELIMITED BY SIZE INTO X
                   ON OVERFLOW DISPLAY "A5" END-STRING
               UNSTRING X DELIMITED BY "," INTO Y
                   ON OVERFLOW DISPLAY "A6" END-UNSTRING
               CALL "NOPE" ON EXCEPTION DISPLAY "A7" END-CALL
               DISPLAY "A8" END-DISPLAY
               EVALUATE B WHEN 0 DISPLAY "A9" END-EVALUATE
               IF B = 0 THEN CONTINUE ELSE DISPLAY "A10" END-IF
               PERFORM 1 TIMES DISPLAY "A11" END-PERFORM
               SET J TO 1
               SEARCH T AT END DISPLAY "A12"
                   WHEN T (J) = 5 CONTINUE END-SEARCH
               OPEN OUTPUT F
               MOVE "AB" TO R
               WRITE R INVALID KEY CONTINUE END-WRITE
               CLOSE F
               OPEN I-O F
               MOVE "AC" TO R
               REWRITE R INVALID KEY DISPLAY "A13" END-REWRITE
               MOVE "A" TO K
               DELETE F INVALID KEY DISPLAY "A14" END-DELETE
               CLOSE F
               OPEN INPUT F
               READ F NEXT AT END DISPLAY "A15" END-READ
               MOVE "A" TO K
               START F KEY > K INVALID KEY DISPLAY "A16" END-START
               CLOSE F
               OPEN OUTPUT P
               MOVE "P" TO PR
               WRITE PR AT END-OF-PAGE CONTINUE END-WRITE
               CLOSE P
               SORT S ON ASCENDING KEY SR
                   INPUT PROCEDURE IS IN-P
                   OUTPUT PROCEDURE IS OUT-P
           END-ADD.
           STOP RUN.
       IN-P.
           MOVE 1 TO SR RELEASE SR.
       OUT-P.
           RETURN S AT END DISPLAY "R1" NOT AT END
               DISPLAY "R2" END-RETURN.
