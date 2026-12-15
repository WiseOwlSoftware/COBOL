      *>--- conformance-case
      *> id: pb7033_linage_counter_scope_85
      *> rules: [1985-GR-X.4.2.4-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:X.4.2.4 GR1: "If the file description entry for a
      *> sequential file contains the LINAGE clause and the EXTERNAL
      *> clause, the LINAGE-COUNTER data item is an external data item.
      *> If the file description entry for a sequential file contains
      *> the
      *> LINAGE clause and the GLOBAL clause, the special register
      *> LINAGE-COUNTER is a global name." GL-FILE is GLOBAL and EX-FILE
      *> is EXTERNAL, each with LINAGE IS 5 LINES, so each counter is
      *> one
      *> digit. §1985:VII.3.7.4 GR9d: the counter "is automatically set
      *> to one at the time an OPEN statement with the OUTPUT phrase is
      *> executed", and GR9c.3 of the same rule: a WRITE without
      *> ADVANCING increments it by one. PB7033-LB, contained in
      *> PB7033-LA, reads the global counter of GL-FILE without
      *> describing the file, and reads the external counter of EX-FILE
      *> through its own description of EX-FILE. Each counter is moved
      *> to a one-digit item and then to an alphanumeric item before it
      *> is displayed, so no device form of a numeric item is read.
      *> The legs fail if the contained program cannot name the global
      *> LINAGE-COUNTER, or reads an external counter that is not the
      *> storage of the container's (the line "LB EXT" would show 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-LA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT GL-FILE ASSIGN TO "PB7033L1".
           SELECT EX-FILE ASSIGN TO "PB7033L2".
       DATA DIVISION.
       FILE SECTION.
       FD  GL-FILE IS GLOBAL
           LINAGE IS 5 LINES.
       01  GL-REC PIC X(5).
       FD  EX-FILE IS EXTERNAL
           LINAGE IS 5 LINES.
       01  EX-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  N1 PIC 9.
       01  N2 PIC 9.
       01  A1 PIC X.
       01  A2 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT GL-FILE EX-FILE.
           MOVE LINAGE-COUNTER OF GL-FILE TO N1.
           MOVE N1 TO A1.
           MOVE LINAGE-COUNTER OF EX-FILE TO N2.
           MOVE N2 TO A2.
           DISPLAY "LA OPEN " A1 " " A2.
           MOVE "AAAAA" TO EX-REC.
           WRITE EX-REC.
           CALL "PB7033-LB".
           MOVE LINAGE-COUNTER OF GL-FILE TO N1.
           MOVE N1 TO A1.
           DISPLAY "LA AFTER " A1.
           CLOSE GL-FILE EX-FILE.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7033-LB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EX-FILE ASSIGN TO "PB7033L2".
       DATA DIVISION.
       FILE SECTION.
       FD  EX-FILE IS EXTERNAL
           LINAGE IS 5 LINES.
       01  EX-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  N1 PIC 9.
       01  A1 PIC X.
       PROCEDURE DIVISION.
       LB-PARA.
           MOVE LINAGE-COUNTER OF EX-FILE TO N1.
           MOVE N1 TO A1.
           DISPLAY "LB EXT " A1.
           MOVE "ROW-1" TO GL-REC.
           WRITE GL-REC.
           WRITE GL-REC.
           MOVE LINAGE-COUNTER OF GL-FILE TO N1.
           MOVE N1 TO A1.
           DISPLAY "LB GLB " A1.
           EXIT PROGRAM.
       END PROGRAM PB7033-LB.
       END PROGRAM PB7033-LA.
