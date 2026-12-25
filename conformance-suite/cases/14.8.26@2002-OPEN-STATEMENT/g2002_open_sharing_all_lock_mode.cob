      *>--- conformance-case
      *> id: g2002_open_sharing_all_lock_mode
      *> rules: [2002-SR-14.8.26.2-6, 2014-SR-14.9.26.2-6,
      *>    2002-SR-8.10-T1.38, SR-14.9.27.3-8, 2014-FMT-14.9.26.1,
      *>    SR-8.10-T3.2]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.2 SR6 - "If the SHARING phrase is omitted from the
      *> OPEN statement and the ALL phrase is specified in the SHARING
      *> clause of the file control entry for file-name-1 or if the ALL
      *> phrase is specified on the OPEN statement, the LOCK MODE clause
      *> shall be specified in the file control entry for file-name-1."
      *> This program is LEGAL under SR6 in all three of its arms, so
      *> that it compiles is the first assertion (an over-broad screen
      *> fails it):
      *>   F-A  clause ALL OTHER, LOCK MODE present, OPEN with the phrase
      *>        omitted: disjunct 1 holds and its consequent is met.
      *>   F-B  no SHARING clause, LOCK MODE present, OPEN SHARING WITH
      *>        ALL OTHER: disjunct 2 holds and its consequent is met.
      *>   F-C  clause ALL OTHER, NO LOCK MODE, OPEN SHARING WITH READ
      *>        ONLY: the phrase is present and is not ALL, so neither
      *>        disjunct holds and SR6 asks nothing.
      *> The statuses show the phrases took effect:
      *>   W=00     F-W creates the file (§2002:14.8.26.3 GR16).
      *>   A=00     F-A opens INPUT, sharing with all other.
      *>   B=00     F-B opens INPUT SHARING WITH ALL OTHER.
      *>   B-REC    F-B reads the record F-W wrote.
      *>   C=00     F-C opens INPUT SHARING WITH READ ONLY.
      *> Each connector opens alone: whether a file is shareable, and so
      *> what a second connector's OPEN meets, is the implementor's
      *> (§2002:14.8.26.3 GR20).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2OPN03.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-W ASSIGN TO "g2opn03.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH NO OTHER
               FILE STATUS IS WS-W.
           SELECT F-A ASSIGN TO "g2opn03.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS WS-A.
           SELECT F-B ASSIGN TO "g2opn03.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS AUTOMATIC
               FILE STATUS IS WS-B.
           SELECT F-C ASSIGN TO "g2opn03.dat"
               ORGANIZATION IS SEQUENTIAL
               SHARING WITH ALL OTHER
               FILE STATUS IS WS-C.
       DATA DIVISION.
       FILE SECTION.
       FD F-W.
       01 R-W PIC X(5).
       FD F-A.
       01 R-A PIC X(5).
       FD F-B.
       01 R-B PIC X(5).
       FD F-C.
       01 R-C PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-W PIC XX.
       01 WS-A PIC XX.
       01 WS-B PIC XX.
       01 WS-C PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT F-W
           DISPLAY "W=" WS-W
           MOVE "HELLO" TO R-W
           WRITE R-W
           CLOSE F-W
           OPEN INPUT F-A
           DISPLAY "A=" WS-A
           CLOSE F-A
           OPEN INPUT SHARING WITH ALL OTHER F-B
           DISPLAY "B=" WS-B
           READ F-B AT END MOVE "EOF" TO R-B END-READ
           DISPLAY "B-REC=" R-B
           CLOSE F-B
           OPEN INPUT SHARING WITH READ ONLY F-C
           DISPLAY "C=" WS-C
           CLOSE F-C
           STOP RUN.
