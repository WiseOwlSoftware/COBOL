      *>--- conformance-case
      *> id: 2014-SR-14_9_23_2-4
      *> rules: [2014-SR-14.9.23.2-4]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.2 SR4 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 repair-r1 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGTWO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "mrg2.srt".
           SELECT I1 ASSIGN TO "mrg2a.dat".
           SELECT I2 ASSIGN TO "mrg2b.dat".
           SELECT G ASSIGN TO "mrg2g.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SA PIC X(3).
       01 SB.
          05 FILLER PIC X.
          05 SK PIC X(2).
       FD I1.
       01 R1 PIC X(3).
       FD I2.
       01 R2 PIC X(3).
       FD G.
       01 RG PIC X(3).
       WORKING-STORAGE SECTION.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT I1.
           MOVE "c10" TO R1. WRITE R1.
           MOVE "a30" TO R1. WRITE R1.
           CLOSE I1.
           OPEN OUTPUT I2.
           MOVE "b20" TO R2. WRITE R2.
           CLOSE I2.
           MERGE SW ASCENDING KEY SK USING I1 I2 GIVING G.
           OPEN INPUT G.
           PERFORM UNTIL E = "Y"
              READ G AT END MOVE "Y" TO E
                 NOT AT END DISPLAY RG
              END-READ
           END-PERFORM.
           CLOSE G.
           STOP RUN.
