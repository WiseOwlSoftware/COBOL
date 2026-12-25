      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-9-2-control
      *> rules: [2014-SR-14.9.36.2-9, 2002-SR-14.8.36.2-9,
      *>    SR-14.9.40.3-9, 1985-SR-XI.4.4.3-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_36_2-9-2: the first key is SK,
      *> which is ascending and lies where the prime record key lies.
      *> The second key, SV, is DESCENDING and lies elsewhere: the rule
      *> is about "the first specification of data-name-1" alone.
      *> Fails if a compiler demands either property of every key.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR9B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SR9BW.TMP".
           SELECT U ASSIGN TO "SR9BU.DAT".
           SELECT F ASSIGN TO "SR9BF.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS IK.
       DATA DIVISION.
       FILE SECTION.
       SD SW.
       01 SR.
          05 SK PIC XX.
          05 SV PIC XX.
       FD U.
       01 UR PIC X(4).
       FD F.
       01 FR.
          05 IK PIC XX.
          05 IV PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT U
           MOVE "0201" TO UR
           WRITE UR
           MOVE "0102" TO UR
           WRITE UR
           CLOSE U
           SORT SW ASCENDING KEY SK DESCENDING KEY SV
               USING U GIVING F
           OPEN INPUT F
           PERFORM 2 TIMES
               READ F
                   AT END DISPLAY "NO RECORD"
                   NOT AT END DISPLAY FR
               END-READ
           END-PERFORM
           CLOSE F
           STOP RUN.
