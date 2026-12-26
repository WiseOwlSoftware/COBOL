      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-23
      *> rules: [2002-GR-14.8.26.3-23, 2014-GR-14.9.26.3-23,
      *>    GR-14.9.27.4-24, 2002-FMT-14.8.26.1, FMT-14.9.27.2]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.7, A.4.12]
      *> source-format: fixed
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
      *> With no RETRY phrase, and with one whose expression is zero,
      *> one attempt is made (§2002:14.6.8.2 GR4a); with 2 TIMES or 5
      *> SECONDS the OPEN is tried again (GR4b). Every way ends in
      *> the same status. How long the attempts take is not looked
      *> at: the interval between them, and the greatest number of
      *> seconds that has a meaning, which may be zero, are the
      *> implementor's (GR1, GR2).
      *> FA then lets the others only read: the open mode decides, so
      *> FB opens for INPUT, and with I-O it ends in the same 61.
      *> The later texts have the same
      *> rules: §2014:14.9.26.3 GR23, §2023:14.9.27.4 GR24, and
      *> §2014:14.7.8.2, §2023:14.7.9.3 for the phrase.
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
       01 N PIC 9 VALUE 0.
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
           OPEN INPUT SHARING WITH ALL OTHER FB
           DISPLAY "RETRY 0 SECONDS"
           OPEN INPUT SHARING WITH ALL OTHER RETRY FOR N SECONDS FB
           DISPLAY "RETRY 2 TIMES"
           OPEN INPUT SHARING WITH ALL OTHER RETRY 2 TIMES FB
           DISPLAY "RETRY 5 SECONDS"
           OPEN INPUT SHARING WITH ALL OTHER RETRY FOR 5 SECONDS FB
           CLOSE FA
           OPEN INPUT SHARING WITH READ ONLY FA
           DISPLAY "HELD FOR READING " FA-ST
           DISPLAY "OPEN MODE INPUT"
           OPEN INPUT SHARING WITH ALL OTHER RETRY 2 TIMES FB
           DISPLAY "SHARED FILE " FB-ST
           CLOSE FB
           DISPLAY "OPEN MODE I-O"
           OPEN I-O SHARING WITH ALL OTHER RETRY 2 TIMES FB
           CLOSE FA
           STOP RUN.
