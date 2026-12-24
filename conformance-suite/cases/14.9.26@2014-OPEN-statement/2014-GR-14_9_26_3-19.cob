      *>--- conformance-case
      *> id: 2014-GR-14_9_26_3-19
      *> rules: [2014-GR-14.9.26.3-19]
      *> accept: [2014]
      *> requires: [2014-A.3-27, 2014-A.4.6, 2014-A.4.11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.9.26.3 GR19 (OPEN statement). An output test: the
      *> program must translate and run at 2014 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by inventory-2014 r19 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPEN19.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FM1 ASSIGN TO "o19m1.dat" FILE STATUS IS S1.
           SELECT FM2 ASSIGN TO "o19m2.dat" FILE STATUS IS S2.
           SELECT FG ASSIGN TO "o19g.dat" FILE STATUS IS SG.
           SELECT FA ASSIGN TO "o19a.dat" FILE STATUS IS SA.
           SELECT FB ASSIGN TO "o19b.dat" FILE STATUS IS SB.
           SELECT FA2 ASSIGN TO "o19a.dat" FILE STATUS IS SA2.
           SELECT FB2 ASSIGN TO "o19b.dat" FILE STATUS IS SB2.
       DATA DIVISION.
       FILE SECTION.
       FD FM1.
       01 R-M1 PIC X(3).
       FD FM2.
       01 R-M2 PIC X(3).
       FD FG.
       01 R-G PIC X(3).
       FD FA.
       01 R-A PIC X(3).
       FD FB.
       01 R-B PIC X(3).
       FD FA2.
       01 R-A2 PIC X(3).
       FD FB2.
       01 R-B2 PIC X(3).
       WORKING-STORAGE SECTION.
       01 S1 PIC XX.
       01 S2 PIC XX.
       01 SG PIC XX.
       01 SA PIC XX.
       01 SB PIC XX.
       01 SA2 PIC XX.
       01 SB2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FM1.
       D1P.
           DISPLAY "USE FM1 " S1
           RESUME AT NEXT STATEMENT.
       D2 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FM2.
       D2P.
           DISPLAY "USE FM2 " S2
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FG
           CLOSE FG
           OPEN INPUT FM1 FM2 FG
           DISPLAY "RESUMED " S1 " " S2 " " SG
           CLOSE FG
           OPEN OUTPUT FA WITH NO REWIND FB
           DISPLAY "NOREW-A " SA " " SB
           CLOSE FA FB
           OPEN OUTPUT FA FB WITH NO REWIND
           DISPLAY "NOREW-B " SA " " SB
           CLOSE FA FB
           OPEN INPUT SHARING WITH NO OTHER FA FB
           DISPLAY "SHARE " SA " " SB
           OPEN INPUT FA2
           OPEN INPUT FB2
           DISPLAY "OTHERS " SA2 " " SB2
           CLOSE FA FB
           STOP RUN.
