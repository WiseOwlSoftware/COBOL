      *>--- conformance-case
      *> id: pb5612_merge_sequence_normal_completion_2002
      *> rules: [2002-GR-14.8.23.3-6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5612 (VCR row 7.133); the repro of the golden-2002-9
      *> integrator (the kb/Work PB5612 addendum of 2026-11-15).
      *> §2002:14.8.23.3 GR6 (cite.py --check): USING records out of
      *> KEY order: "the EC-SORT-MERGE-SEQUENCE exception condition is
      *> set to exist, all files associated with the MERGE statement
      *> are closed". EC-SORT-MERGE-SEQUENCE is Fatal and checking is
      *> on, so the fatal exception procedure decides
      *> (§2002:14.5.12.1.2 GR2, cite.py --check): "If execution of
      *> the declarative completes normally the execution of the run
      *> unit is terminated abnormally"; the 2002 text has no item for
      *> a SORT or MERGE statement. D-SM ends with no RESUME, so it
      *> completes normally. Expected: "SM=EC-SORT-MERGE-SEQUENCE",
      *> then the run unit ends (stderr and exit status are not
      *> compared): "AFTER" is never displayed (the 2023 reading of
      *> §2023:14.6.13.1.3 GR2 prints it and the CLOSE results; the
      *> resuming twin is g2mrgs6-merge-sequence-closes).
       >>TURN EC-SORT-MERGE-SEQUENCE EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5612MS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT M-A ASSIGN TO "pb5612ms2a.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MAS.
           SELECT M-B ASSIGN TO "pb5612ms2b.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS MBS.
           SELECT G-OUT ASSIGN TO "pb5612ms2g.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS GOS.
           SELECT S2 ASSIGN TO "pb5612ms2s.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  M-A.
       01  A-REC         PIC X(3).
       FD  M-B.
       01  B-REC         PIC X(3).
       FD  G-OUT.
       01  G-REC         PIC X(3).
       SD  S2.
       01  S2-REC        PIC X(3).
       WORKING-STORAGE SECTION.
       01  MAS           PIC XX.
       01  MBS           PIC XX.
       01  GOS           PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SM SECTION.
           USE AFTER EXCEPTION CONDITION EC-SORT-MERGE-SEQUENCE.
       D-SM-P.
           DISPLAY "SM=" FUNCTION EXCEPTION-STATUS.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-IO-P.
           DISPLAY "IO=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT M-A M-B.
           MOVE "BBB" TO A-REC.
           WRITE A-REC.
           MOVE "AAA" TO A-REC.
           WRITE A-REC.
           MOVE "CCC" TO B-REC.
           WRITE B-REC.
           CLOSE M-A M-B.
           MERGE S2 ON ASCENDING KEY S2-REC
               USING M-A M-B GIVING G-OUT.
           DISPLAY "AFTER".
           CLOSE M-A.
           DISPLAY "MAS=" MAS.
           CLOSE M-B.
           DISPLAY "MBS=" MBS.
           CLOSE G-OUT.
           DISPLAY "GOS=" GOS.
           STOP RUN.
