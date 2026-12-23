      *>--- conformance-case
      *> id: 2014-GR-14_9_23_3-5
      *> rules: [2014-GR-14.9.23.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.23.3 GR5 (MERGE statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r18 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> portable: unverified
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G5ALF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS PRG-AN PRG-NAT.
       SPECIAL-NAMES.
           ALPHABET PRG-AN IS "BCA"
           ALPHABET PRG-NAT FOR NATIONAL IS N"CAB"
           ALPHABET ST-AN IS "CBA"
           ALPHABET ST-NAT FOR NATIONAL IS N"BAC".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "G5ALFw.tmp".
           SELECT F1 ASSIGN TO "G5ALF1.dat".
           SELECT F2 ASSIGN TO "G5ALF2.dat".
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC A.
       FD F1.
       01 R1 PIC A.
       FD F2.
       01 R2 PIC A.
       WORKING-STORAGE SECTION.
       01 EOF-M PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F1.
           MOVE "B" TO R1. WRITE R1.
           MOVE "A" TO R1. WRITE R1.
           CLOSE F1.
           OPEN OUTPUT F2.
           MOVE "C" TO R2. WRITE R2.
           CLOSE F2.
           DISPLAY "PROGRAM".
           MERGE SW ON ASCENDING KEY SK USING F1 F2
               OUTPUT PROCEDURE IS MOUT.
           DISPLAY "FOR NATIONAL ONLY".
           MERGE SW ON ASCENDING KEY SK
               COLLATING SEQUENCE FOR NATIONAL IS ST-NAT
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT.
           DISPLAY "STATEMENT".
           MERGE SW ON ASCENDING KEY SK
               COLLATING SEQUENCE IS ST-AN ST-NAT
               USING F1 F2
               OUTPUT PROCEDURE IS MOUT.
           STOP RUN.
       MOUT.
           MOVE "N" TO EOF-M.
           PERFORM UNTIL EOF-M = "Y"
               RETURN SW AT END MOVE "Y" TO EOF-M
                   NOT AT END DISPLAY SK
               END-RETURN
           END-PERFORM.
