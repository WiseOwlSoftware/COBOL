      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-sort
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> (From 2023 a SORT in an input procedure is refused at compile
      *>     time, so the program is of 2002 and 2014.)
      *> EC-FLOW-RELEASE  the record is not released.
      *> EC-FLOW-RETURN  the at end condition.
      *> EC-SORT-MERGE-ACTIVE  the nested SORT is executed; a RETURN in
      *>     the input procedure is at end, a RELEASE in the output
      *>     procedure is not kept.
      *> EC-SORT-MERGE-RETURN  at end again.
      *> EC-SORT-MERGE-RELEASE  the size of the DEPENDING ON item cuts
      *>     or fills the record.
      *> EC-SORT-MERGE-SEQUENCE  2222, 1111 of the first file, then
      *>     3333.
      *> EC-SORT-MERGE-FILE-OPEN  status 41 of the implicit OPEN is
      *>     stored and execution goes on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A163E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "d14a163es1".
           SELECT S2 ASSIGN TO "d14a163es2".
           SELECT S3 ASSIGN TO "d14a163es3".
           SELECT A1 ASSIGN TO "d14a163ea1.dat" FILE STATUS IS FA.
           SELECT A2 ASSIGN TO "d14a163ea2.dat" FILE STATUS IS FB.
           SELECT A3 ASSIGN TO "d14a163ea3.dat" FILE STATUS IS FC.
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 R1 PIC X(4).
       SD S2.
       01 R2 PIC X(4).
       SD S3 RECORD VARYING IN SIZE FROM 2 TO 4 CHARACTERS
           DEPENDING ON L3.
       01 R3.
          05 K3 PIC X(2).
          05 PIC X(2).
       FD A1.
       01 AR1 PIC X(4).
       FD A2.
       01 AR2 PIC X(4).
       FD A3.
       01 AR3 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FA PIC XX.
       01 FB PIC XX.
       01 FC PIC XX.
       01 L3 PIC 9 VALUE 4.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           MOVE "RRRR" TO R1
           RELEASE R1
           DISPLAY "FLOW-RELEASE"
           RETURN S1 AT END DISPLAY "FLOW-RETURN AT END"
               NOT AT END DISPLAY "FLOW-RETURN RECORD"
           END-RETURN
           SORT S1 ON ASCENDING KEY R1
               INPUT PROCEDURE IS IN1 OUTPUT PROCEDURE IS OUT1
           SORT S3 ON ASCENDING KEY K3
               INPUT PROCEDURE IS IN3 OUTPUT PROCEDURE IS OUT3
           OPEN OUTPUT A1
           MOVE "2222" TO AR1 WRITE AR1
           MOVE "1111" TO AR1 WRITE AR1
           CLOSE A1
           OPEN OUTPUT A2
           MOVE "3333" TO AR2 WRITE AR2
           CLOSE A2
           MERGE S1 ON ASCENDING KEY R1 USING A1 A2 GIVING A3
           DISPLAY "SEQUENCE " FA " " FB " " FC
           OPEN INPUT A3
           PERFORM 3 TIMES
               READ A3 END-READ
               DISPLAY "MERGED " AR3 " " FC
           END-PERFORM
           CLOSE A3
           OPEN INPUT A1
           SORT S1 ON ASCENDING KEY R1 USING A1 GIVING A3
           DISPLAY "FILE-OPEN " FA
           CLOSE A1
           STOP RUN.
       IN1 SECTION.
       I1.
           MOVE "AAAA" TO R1 RELEASE R1
           SORT S2 ON ASCENDING KEY R2
               INPUT PROCEDURE IS IN2 OUTPUT PROCEDURE IS OUT2
           DISPLAY "ACTIVE INNER DONE"
           RETURN S1 AT END DISPLAY "RETURN IN INPUT AT END"
               NOT AT END DISPLAY "RETURN IN INPUT " R1
           END-RETURN.
       OUT1 SECTION.
       O1.
           MOVE "ZZZZ" TO R1 RELEASE R1
           RETURN S1 AT END DISPLAY "END0"
              NOT AT END DISPLAY "RET " R1 END-RETURN
           RETURN S1 AT END DISPLAY "END1"
              NOT AT END DISPLAY "RET " R1 END-RETURN
           RETURN S1 AT END DISPLAY "SORT-MERGE-RETURN AT END"
              NOT AT END DISPLAY "RET " R1 END-RETURN.
       IN2 SECTION.
       I2.
           MOVE "INNR" TO R2 RELEASE R2.
       OUT2 SECTION.
       O2.
           RETURN S2 AT END DISPLAY "INNER END"
              NOT AT END DISPLAY "INNER " R2 END-RETURN.
       IN3 SECTION.
       I3.
           MOVE "ABCD" TO R3 MOVE 1 TO L3 RELEASE R3
           MOVE "BCDE" TO R3 MOVE 6 TO L3 RELEASE R3.
       OUT3 SECTION.
       O3.
           PERFORM 2 TIMES
              RETURN S3 AT END DISPLAY "END3"
              NOT AT END DISPLAY "RELEASE SIZE " L3 " [" R3 "]"
              END-RETURN
           END-PERFORM.
