      *>--- conformance-case
      *> id: 2014-GR-14_6_2_1_2_1-3
      *> rules: [2014-GR-14.6.2.1.2.1-3, GR-14.6.2.3.2-3,
      *>    2002-GR-14.5.2.1.2.1-3, 2002-GR-14.8.5.3-4, 2014-GR-14.9.5.3-4, GR-14.9.5.4-4,
      *>    2014-GR-8.6.3-p6,
      *>    2002-GR-8.6.3-p6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.2.1.2.1 GR3 (Initial and last-used states of data).
      *> An output test: the program must translate and run at 2014 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by inventory-2014 r15 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> draft 2014-GR-14.6.2.1.2.1-3: CANCEL of an indirectly
      *> containing program returns the program to its initial state
      *> "The first time the program in which it is described is
      *> activated after the execution of a CANCEL statement": K is 3 in
      *> the third call, and in the fourth, the second after the CANCEL,
      *> it has its last-used value, 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANIM.
       PROCEDURE DIVISION.
       M-P.
           CALL "CANIA"
           CALL "CANIA"
           CANCEL "CANIA"
           CALL "CANIA"
           CALL "CANIA"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANIA.
       PROCEDURE DIVISION.
       A-P.
           CALL "CANIB"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANIB.
       PROCEDURE DIVISION.
       B-P.
           CALL "CANIC"
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CANIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 3.
       01 K-E PIC X.
       PROCEDURE DIVISION.
       C-P.
           MOVE K TO K-E
           DISPLAY "K=" K-E
           ADD 1 TO K
           GOBACK.
       END PROGRAM CANIC.
       END PROGRAM CANIB.
       END PROGRAM CANIA.
       END PROGRAM CANIM.
