      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-10-control
      *> rules: [2002-SR-14.8.23.2-10, 2014-SR-14.9.23.2-10,
      *>    SR-14.9.24.3-10, 1985-SR-XI.4.1.3-10]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of
      *> 2002-SR-14_8_23_2-10:
      *> the same program with the violation removed. The rule is of
      *> the first data-name-1 alone: SW-KEY is ASCENDING and at the
      *> place of the prime record key. The second, SW-REST, is
      *> neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGIDXB-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "mrgin1.dat".
           SELECT IN2 ASSIGN TO "mrgin2.dat".
           SELECT OUTF ASSIGN TO "mrgout.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS OUT-KEY.
           SELECT SW ASSIGN TO "mrgsw.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(8).
       FD  IN2.
       01  IN2-REC PIC X(8).
       FD  OUTF.
       01  OUT-REC.
           05 OUT-DATA PIC X(3).
           05 OUT-KEY  PIC X(3).
           05 OUT-REST PIC X(2).
       SD  SW.
       01  SW-REC.
           05 SW-DATA  PIC X(3).
           05 SW-KEY   PIC 9(3).
           05 SW-REST  PIC 9(2).
       WORKING-STORAGE SECTION.
       01  EOF-SW PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT IN1
           MOVE "AAA10011" TO IN1-REC
           WRITE IN1-REC
           MOVE "CCC30033" TO IN1-REC
           WRITE IN1-REC
           CLOSE IN1
           OPEN OUTPUT IN2
           MOVE "BBB20022" TO IN2-REC
           WRITE IN2-REC
           CLOSE IN2
           MERGE SW ON ASCENDING KEY SW-KEY DESCENDING KEY SW-REST
               USING IN1 IN2
               GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL EOF-SW = "Y"
               READ OUTF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
