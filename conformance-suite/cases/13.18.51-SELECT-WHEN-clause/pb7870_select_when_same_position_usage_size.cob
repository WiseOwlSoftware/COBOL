      *>--- conformance-case
      *> id: pb7870_select_when_same_position_usage_size
      *> rules: [SR-13.18.51.3-4, 2002-SR-13.16.49.2-4,
      *>     2014-SR-13.18.51.2-4, 2002-SR-13.16.50.2-3,
      *>    2014-SR-13.18.52.2-3, SR-13.18.52.3-3, 2002-SR-8.3.1.1-5,
      *>    2014-SR-8.3.1.1-5, SR-8.3.2.1-5]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> kb/Work PB7870. §2023:13.18.51.3 SR4 (§2002:13.16.49.2 SR4,
      *> §2014:13.18.51.2 SR4): "For a given file description entry,
      *> all instances of condition-name-1 shall be associated with a
      *> conditional variable defined at the same position in the
      *> record, with the same usage, and with the same size." The rule
      *> names three things and no more, so each pair below agrees: PIC
      *> X with PIC 9 (both usage display, one byte); a group of two
      *> characters with PIC XX ("An alphanumeric group item is treated
      *> as though it had a usage of display", §2023:8.5.2.1); PIC N
      *> with PIC 9 of usage national; a national group with PIC NN and
      *> a bit group with PIC 1(2) (§2023:13.18.29.4 GR1b and GR2b
      *> treat each as an elementary item of its usage); PIC Z9 with
      *> PIC XX.
      *> File F has a CODE-SET clause, so WRITE FILE evaluates its
      *> conditions (GR1): "Axyz" and "1xyz" are each selected (00);
      *> "2xyz" makes neither condition true (45, GR4), and the USE
      *> procedure ends the run.
      *> Why it can fail: a compiler that also compares the category,
      *> or that gives a group no usage, refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7870A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7870a.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT G ASSIGN TO "pb7870a2.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT N ASSIGN TO "pb7870a3.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT M ASSIGN TO "pb7870a4.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT B ASSIGN TO "pb7870a5.dat" ORGANIZATION IS SEQUENTIAL.
           SELECT E ASSIGN TO "pb7870a6.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-A SELECT WHEN F-IS-A.
           05  F-A-KEY PIC X.
               88  F-IS-A VALUE "A".
           05  F-A-TXT PIC X(3).
       01  F-B SELECT WHEN F-IS-ONE.
           05  F-B-KEY PIC 9.
               88  F-IS-ONE VALUE 1.
           05  F-B-TXT PIC X(3).
      *> an alphanumeric group has usage display (8.5.2)
       FD  G.
       01  G-A SELECT WHEN G-IS-A.
           05  G-A-KEY.
               88  G-IS-A VALUE "AA".
               10  G-A-1 PIC X.
               10  G-A-2 PIC X.
       01  G-B SELECT WHEN G-IS-B.
           05  G-B-KEY PIC XX.
               88  G-IS-B VALUE "BB".
       FD  N.
       01  N-A SELECT WHEN N-IS-A.
           05  N-A-KEY PIC N.
               88  N-IS-A VALUE N"A".
       01  N-B SELECT WHEN N-IS-B.
           05  N-B-KEY PIC 9 USAGE NATIONAL.
               88  N-IS-B VALUE 1.
      *> a national group is an item of usage national (13.18.29.3 GR2)
       FD  M.
       01  M-A SELECT WHEN M-IS-A.
           05  M-A-KEY GROUP-USAGE NATIONAL.
               88  M-IS-A VALUE N"AA".
               10  M-A-1 PIC NN.
       01  M-B SELECT WHEN M-IS-B.
           05  M-B-KEY PIC NN.
               88  M-IS-B VALUE N"BB".
      *> a bit group is an item of usage bit (13.18.29.3 GR1)
       FD  B.
       01  B-A SELECT WHEN B-IS-A.
           05  B-A-KEY GROUP-USAGE BIT.
               88  B-IS-A VALUE B"10".
               10  B-A-1 PIC 1(2) USAGE BIT.
       01  B-B SELECT WHEN B-IS-B.
           05  B-B-KEY PIC 1(2) USAGE BIT.
               88  B-IS-B VALUE B"11".
       FD  E.
       01  E-A SELECT WHEN E-IS-A.
           05  E-A-KEY PIC Z9.
               88  E-IS-A VALUE " 1".
       01  E-B SELECT WHEN E-IS-B.
           05  E-B-KEY PIC XX.
               88  E-IS-B VALUE "BB".
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  SRC PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERROR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERROR-1.
           DISPLAY "2 " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       MAIN.
           OPEN OUTPUT F
           MOVE "Axyz" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "A " FS
           MOVE "1xyz" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "1 " FS
           MOVE "2xyz" TO SRC
           WRITE FILE F FROM SRC
           DISPLAY "NOT REACHED"
           STOP RUN.
