      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-23
      *> rules: [2002-GR-14.8.26.3-23]
      *> accept: [2002]
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.26.3 GR23: "The RETRY phrase is used to control
      *> the behavior of an OPEN statement when the open mode or
      *> sharing mode requested conflicts with those of other file
      *> connectors that are currently associated with the physical
      *> file. The I-O status is set in accordance with the rules in
      *> 14.6.8, RETRY phrase." With no conflict the phrase changes
      *> nothing: 00. FA then holds the file with SHARING WITH NO
      *> OTHER, and this run unit cannot release it, so every OPEN of
      *> FB ends with the status of the sharing conflict, 61, for
      *> which the USE procedure of FB resumes after the OPEN.
      *> What the phrase controls is when it ends. RETRY FOR 5
      *> SECONDS gives a timeout period of 5 seconds, during which
      *> the OPEN is tried again (§2002:14.6.8.2 GR2), so at least 3
      *> seconds go by on a clock of whole seconds. With no RETRY
      *> phrase, and with one whose expression is zero, the OPEN is
      *> unsuccessful at once (GR4a): less than 3 seconds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNRTRY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEED ASSIGN TO "opnrtry.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FA ASSIGN TO "opnrtry.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FA-ST.
           SELECT FB ASSIGN TO "opnrtry.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
               FILE STATUS IS FB-ST.
       DATA DIVISION.
       FILE SECTION.
       FD SEED.
       01 SEED-R PIC X(4).
       FD FA.
       01 FA-R PIC X(4).
       FD FB.
       01 FB-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FA-ST PIC XX.
       01 FB-ST PIC XX.
       01 T1 PIC 9(14).
       01 T2 PIC 9(14).
       01 N PIC 9 VALUE 0.
       01 NOW.
          05 NOW-D PIC 9(8).
          05 NOW-H PIC 99.
          05 NOW-M PIC 99.
          05 NOW-S PIC 99.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FB.
       E-1-P.
           DISPLAY "  CONFLICT " FB-ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT SEED
           MOVE "DATA" TO SEED-R
           WRITE SEED-R
           CLOSE SEED
           OPEN INPUT RETRY 2 TIMES FA
           DISPLAY "FREE FILE " FA-ST
           OPEN INPUT RETRY FOR 1 SECONDS FB
           DISPLAY "SHARED FILE " FB-ST
           CLOSE FA FB
           OPEN INPUT SHARING WITH NO OTHER RETRY 2 TIMES FA
           DISPLAY "HELD ALONE " FA-ST
           DISPLAY "NO RETRY"
           PERFORM GET-T1
           OPEN INPUT SHARING WITH ALL OTHER FB
           PERFORM GET-T2
           IF T2 - T1 < 3
               DISPLAY "  ENDED AT ONCE"
           ELSE
               DISPLAY "  TOOK SECONDS"
           END-IF
           DISPLAY "RETRY 0 SECONDS"
           PERFORM GET-T1
           OPEN INPUT SHARING WITH ALL OTHER RETRY FOR N SECONDS FB
           PERFORM GET-T2
           IF T2 - T1 < 3
               DISPLAY "  ENDED AT ONCE"
           ELSE
               DISPLAY "  TOOK SECONDS"
           END-IF
           DISPLAY "RETRY 2 TIMES"
           OPEN INPUT SHARING WITH ALL OTHER RETRY 2 TIMES FB
           DISPLAY "RETRY 5 SECONDS"
           PERFORM GET-T1
           OPEN INPUT SHARING WITH ALL OTHER RETRY FOR 5 SECONDS FB
           PERFORM GET-T2
           IF T2 - T1 < 3
               DISPLAY "  ENDED AT ONCE"
           ELSE
               DISPLAY "  TOOK SECONDS"
           END-IF
           CLOSE FA
           STOP RUN.
       GET-T1.
           MOVE FUNCTION CURRENT-DATE TO NOW
           COMPUTE T1 = 86400 * FUNCTION INTEGER-OF-DATE (NOW-D)
               + 3600 * NOW-H + 60 * NOW-M + NOW-S.
       GET-T2.
           MOVE FUNCTION CURRENT-DATE TO NOW
           COMPUTE T2 = 86400 * FUNCTION INTEGER-OF-DATE (NOW-D)
               + 3600 * NOW-H + 60 * NOW-M + NOW-S.
