      *>--- conformance-case
      *> id: key_level_and_national_sequences
      *> rules: [2002-SR-12.3.4.6.2-2, 2002-SR-12.3.4.6.2-4,
      *>    2002-SR-12.3.4.6.2-5]
      *> accept: [2002]
      *> requires: [A.3-40, A.3-41]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.6.2: the file has a file-level clause for
      *> national keys, whose alphabet NU is national (SR2), and
      *> two key-level ones: for the record-key-name PRIME of the
      *> RECORD KEY clause (SR5) and for the data-name GA of an
      *> ALTERNATE RECORD KEY clause (SR4), both with the alphabet
      *> REV, C before B before A.
      *> Records: 1 has the prime AB, GA C, GN 2; 2 has BA, A, 3; 3
      *> has BB, B, 1. Read in ascending order of each key by its
      *> own sequence: the prime under REV is BB, BA, AB: 3 2 1; GA
      *> under REV is C, B, A: 1 3 2; GN under UCS-4 is 1, 2, 3: 3
      *> 1 2. A random READ of the lowest value makes the alternate
      *> key the key of reference.
      *> Without the key-level clauses the usual order would give 1
      *> 2 3 and 2 3 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KEYSEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "CBA"
           ALPHABET NU FOR NATIONAL IS UCS-4.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "KEYSEQ.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS PRIME SOURCE IS G1 G2
               ALTERNATE RECORD KEY IS GA
               ALTERNATE RECORD KEY IS GN
               COLLATING SEQUENCE FOR NATIONAL IS NU
               COLLATING SEQUENCE OF PRIME IS REV
               COLLATING SEQUENCE OF GA IS REV
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  GR.
           05  G1 PIC X.
           05  GA PIC X.
           05  G2 PIC X.
           05  GT PIC X.
           05  GN PIC N.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT G
           MOVE "A" TO G1 MOVE "B" TO G2 MOVE "C" TO GA
           MOVE N"2" TO GN MOVE "1" TO GT WRITE GR
           DISPLAY "WRITE " FS
           MOVE "B" TO G1 MOVE "A" TO G2 MOVE "A" TO GA
           MOVE N"3" TO GN MOVE "2" TO GT WRITE GR
           DISPLAY "WRITE " FS
           MOVE "B" TO G1 MOVE "B" TO G2 MOVE "B" TO GA
           MOVE N"1" TO GN MOVE "3" TO GT WRITE GR
           DISPLAY "WRITE " FS
           CLOSE G
           OPEN INPUT G
           READ G NEXT RECORD
           DISPLAY "PRIME " GT " " FS
           PERFORM TWO-MORE
           MOVE "C" TO GA
           READ G KEY IS GA
           DISPLAY "GA " GT " " FS
           PERFORM TWO-MORE
           MOVE N"1" TO GN
           READ G KEY IS GN
           DISPLAY "GN " GT " " FS
           PERFORM TWO-MORE
           CLOSE G
           STOP RUN.
       TWO-MORE.
           PERFORM 2 TIMES
               READ G NEXT RECORD
               DISPLAY "NEXT " GT " " FS
           END-PERFORM.
