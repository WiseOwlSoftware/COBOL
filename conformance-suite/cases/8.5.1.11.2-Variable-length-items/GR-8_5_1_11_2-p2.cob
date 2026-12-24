      *>--- conformance-case
      *> id: GR-8_5_1_11_2-p2
      *> rules: [GR-8.5.1.11.2-p2]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.11.2. The address of the neighbor of a
      *> dynamic-capacity table is observable. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NBRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC X(2) VALUE "aa".
          05 T PIC X(2) OCCURS DYNAMIC CAPACITY IN C FROM 1.
          05 E PIC X(2) VALUE "ee".
       01 P2 USAGE POINTER.
       01 P3 USAGE POINTER.
       01 V PIC X(2) BASED.
       PROCEDURE DIVISION.
           SET P2 TO ADDRESS OF E
           SET P3 TO ADDRESS OF A
           MOVE "zz" TO T(9)
           IF P2 = ADDRESS OF E DISPLAY "E SAME" ELSE DISPLAY "E MOVED".
           IF P3 = ADDRESS OF A DISPLAY "A SAME" ELSE DISPLAY "A MOVED".
           SET ADDRESS OF V TO P2
           DISPLAY "V[" V "]"
           MOVE "RR" TO V
           DISPLAY "E[" E "]"
           SET C TO 1
           IF P2 = ADDRESS OF E DISPLAY "E SAME" ELSE DISPLAY "E MOVED".
           STOP RUN.
