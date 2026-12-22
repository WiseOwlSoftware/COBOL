      *>--- conformance-case
      *> id: wo2002-use-fatal-io-terminates-sort
      *> rules: [2002-DOC-B.1-181, 2014-DOC-A.1-200]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5727. WiseOwl COBOL's determination of §2002:B.1 item
      *> 181 (docs/CONFORMANCE.md 2002-DOC-B.1-181): with checking for
      *> EC-I-O enabled, when the format 3 USE procedure for a fatal
      *> EC-I-O condition completes normally, the run unit is terminated
      *> abnormally - here after the implicit OPEN of SORT ... USING of a missing file (status 35).
      *> That is a choice §2002:14.8.45.3 GR12 and §2002:9.1.12 allow and
      *> the action §2002:14.5.12.1.2 item 2 requires; the 2002 text
      *> leaves open which governs, and terminating conforms under both.
      *> Expected: BEFORE, IN USE FS=35, and no further line.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WO181S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "nofile181"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT S ASSIGN TO "wk181".
           SELECT G ASSIGN TO "out181"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       SD  S.
       01  S-REC PIC X(10).
       FD  G.
       01  G-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       D-IO-P.
           DISPLAY "IN USE FS=" FS.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE".
           SORT S ON ASCENDING KEY S-REC USING F GIVING G.
           DISPLAY "AFTER".
           STOP RUN.
