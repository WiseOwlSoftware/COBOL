      *>--- conformance-case
      *> id: 2002-SR-14_8_23_2-10
      *> rules: [2002-SR-14.8.23.2-10, 2014-SR-14.9.23.2-10,
      *>    SR-14.9.24.3-10, 1985-SR-XI.4.1.3-10]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: 2002-SR-14_8_23_2-10-control
      *>---
      *> §2002:14.8.23.2 SR10 (MERGE statement). A refusal: the rule
      *> forbids line 47 of the program below, and WiseOwl refuses it at
      *> 2002 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2002 w1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> §2002:14.8.23.2 SR10: with an indexed GIVING file, the first
      *> KEY's data item "shall occupy the same byte positions in its
      *> record as the data item associated with the prime record key
      *> for that file." OUTF's prime key OUT-KEY is bytes 1-3; SW-KEY,
      *> the first MERGE key, is bytes 4-6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGIDXB.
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
           05 OUT-KEY  PIC X(3).
           05 OUT-DATA PIC X(5).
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
           MERGE SW ON ASCENDING KEY SW-KEY
               USING IN1 IN2
<<             GIVING OUTF
           OPEN INPUT OUTF
           PERFORM UNTIL EOF-SW = "Y"
               READ OUTF
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY OUT-REC
               END-READ
           END-PERFORM
           CLOSE OUTF
           STOP RUN.
