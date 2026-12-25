      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-13-control
      *> rules: [2014-SR-14.9.23.2-13, 2002-SR-14.8.23.2-13,
      *>    SR-14.9.24.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2014-SR-14_9_23_2-13:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DREL-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.dat".
           SELECT U1 ASSIGN TO "U1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               RELATIVE KEY IS RK.
           SELECT U2 ASSIGN TO "U2.dat".
           SELECT G1 ASSIGN TO "G1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SW-REC.
          05 SW-K PIC 99.
          05 SW-X PIC X(2).
       FD U1.
       01 U1-REC PIC X(4).
       FD U2.
       01 U2-REC PIC X(4).
       FD G1.
       01 G1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 RK PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT U1 U2.
           CLOSE U1 U2.
           MERGE SW ASCENDING KEY SW-K USING U1 U2 GIVING G1.
           DISPLAY "OK"
           STOP RUN.
