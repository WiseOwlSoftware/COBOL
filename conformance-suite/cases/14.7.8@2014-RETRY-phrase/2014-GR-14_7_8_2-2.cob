      *>--- conformance-case
      *> id: 2014-GR-14_7_8_2-2
      *> rules: [2014-GR-14.7.8.2-2]
      *> accept: [2014]
      *> requires: [2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:14.7.8.2 GR2 (RETRY phrase). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.7.8.2-2: a FOR amount above the maximum of 0
      *> gives a timeout period of no length
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RTYSECS.
      *> 2014-GR-14.7.8.2-2: the maximum meaningful value of
      *> arithmetic-expression-2 is 0, so a greater one is replaced
      *> by 0 and the timeout period has no length: an OPEN refused
      *> by a second file connector of the run unit returns with 61
      *> at once whatever the amount. A compiler that waited out the
      *> 30 seconds prints WAITED.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "RTYSECS"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS1.
           SELECT F2 ASSIGN TO "RTYSECS"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(4).
       FD F2.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS1 PIC XX.
       01 FS2 PIC XX.
       01 T0 PIC 9(8).
       01 T1 PIC 9(8).
       01 S0 PIC 9(6).
       01 S1 PIC 9(6).
       01 D  PIC S9(6).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SHARING WITH NO OTHER F1.
           DISPLAY "HELD " FS1.
           ACCEPT T0 FROM TIME.
           OPEN INPUT RETRY FOR 30 SECONDS F2.
           ACCEPT T1 FROM TIME.
           COMPUTE S0 = FUNCTION INTEGER (T0 / 1000000) * 3600
               + FUNCTION MOD (FUNCTION INTEGER (T0 / 10000), 100) * 60
               + FUNCTION MOD (FUNCTION INTEGER (T0 / 100), 100).
           COMPUTE S1 = FUNCTION INTEGER (T1 / 1000000) * 3600
               + FUNCTION MOD (FUNCTION INTEGER (T1 / 10000), 100) * 60
               + FUNCTION MOD (FUNCTION INTEGER (T1 / 100), 100).
           COMPUTE D = S1 - S0.
           IF D < 0 ADD 86400 TO D.
           IF D < 25
               DISPLAY "SECONDS " FS2 " AT ONCE"
           ELSE
               DISPLAY "SECONDS " FS2 " WAITED"
           END-IF.
           CLOSE F1.
           STOP RUN.
