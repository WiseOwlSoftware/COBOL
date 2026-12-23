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
      *> OTHER, and this run unit cannot release it during the
      *> retries, so the OPEN of FB ends unsuccessful after 2 of them
      *> with the sharing conflict's status, 61. Its USE procedure
      *> ends the run unit.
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
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON FB.
       E-1-P.
           DISPLAY "CONFLICT AFTER RETRIES " FB-ST
           STOP RUN.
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
           OPEN INPUT SHARING WITH ALL OTHER RETRY 2 TIMES FB
           DISPLAY "FB OPENED"
           CLOSE FA FB
           STOP RUN.
