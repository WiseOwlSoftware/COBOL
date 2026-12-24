      *>--- conformance-case
      *> id: 2002-GR-9_1_14-p8-2
      *> rules: [2002-GR-9.1.14-p8, 2014-GR-9.1.14-p8,
      *>    2014-GR-9.1.14-p1]
      *> accept: [2002, 2014]
      *> requires: [2002-B.3-24, 2014-A.4.6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:9.1.14 p8: the file lock is set when the OPEN
      *> statement completes successfully. An unsuccessful OPEN of an
      *> absent file leaves no lock, a successful one refuses the
      *> second connector (61), and CLOSE gives the lock up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LKATOM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "LKATOM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SA.
           SELECT B ASSIGN TO "LKATOM.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SB.
       DATA DIVISION.
       FILE SECTION.
       FD A.
       01 AR PIC X(4).
       FD B.
       01 BR PIC X(4).
       WORKING-STORAGE SECTION.
       01 SA PIC XX.
       01 SB PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *    An unsuccessful OPEN sets no file lock.
           OPEN INPUT SHARING WITH NO OTHER A
           DISPLAY "A-MISSING " SA
           OPEN OUTPUT SHARING WITH NO OTHER B
           DISPLAY "B-CREATE " SB
      *    A successful OPEN has set it when it completes.
           OPEN INPUT A
           DISPLAY "A-WHILE-B " SA
           MOVE "DATA" TO BR
           WRITE BR
           CLOSE B
           OPEN INPUT SHARING WITH NO OTHER A
           DISPLAY "A-ALONE " SA
           OPEN INPUT B
           DISPLAY "B-WHILE-A " SB
           CLOSE A
           OPEN INPUT B
           DISPLAY "B-AFTER " SB
           CLOSE B
           STOP RUN.
