      *>--- conformance-case
      *> id: 2002-GR-14_8_6_3-2
      *> rules: [2002-GR-14.8.6.3-2]
      *> accept: [2002]
      *> requires: [A.3-28, A.3-30]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.6.3 GR2 divides files into non-unit, sequential
      *> single-unit, sequential multi-unit and non-sequential ones,
      *> and table 15 gives each form of CLOSE its effect by
      *> category. Whether SQ's medium has units is the
      *> implementor's, so the test reads what table 15 gives a
      *> one-record sequential file in every category: NO REWIND
      *> closes it (c), UNIT is successful and leaves it open (f),
      *> with no next record after the only one read, and CLOSE WITH
      *> LOCK is successful (e; that a locked file cannot be opened
      *> again is shown on RL alone). The relative file
      *> RL is of category d, where CLOSE closes it (c) and LOCK
      *> locks it (e). A status is shown by its first digit, since 00
      *> and 07 part by the category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLOSECAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "CLCATSQ"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SQ-ST.
           SELECT RL ASSIGN TO "CLCATRL"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS RL-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  SQ.
       01  SQ-REC PIC X(4).
       FD  RL.
       01  RL-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  SQ-ST PIC XX VALUE SPACES.
       01  RL-ST PIC XX VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       RL-ERR SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON RL.
       RL-ERR-P.
           DISPLAY "RL LOCKED " RL-ST
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT SQ
           MOVE "AAAA" TO SQ-REC
           WRITE SQ-REC
           CLOSE SQ WITH NO REWIND
           DISPLAY "SQ NO REWIND " SQ-ST (1:1)
           OPEN INPUT SQ
           DISPLAY "SQ OPEN " SQ-ST (1:1)
           READ SQ AT END DISPLAY "SQ EMPTY" END-READ
           DISPLAY "SQ RECORD " SQ-REC
           CLOSE SQ UNIT
           DISPLAY "SQ UNIT " SQ-ST (1:1)
           READ SQ
               AT END DISPLAY "SQ STILL OPEN, AT END " SQ-ST
               NOT AT END DISPLAY "SQ ANOTHER RECORD"
           END-READ
           CLOSE SQ WITH LOCK
           DISPLAY "SQ LOCK " SQ-ST (1:1)
           OPEN OUTPUT RL
           MOVE "RRRR" TO RL-REC
           WRITE RL-REC
           CLOSE RL
           DISPLAY "RL CLOSE " RL-ST
           OPEN INPUT RL
           DISPLAY "RL OPEN " RL-ST
           CLOSE RL WITH LOCK
           DISPLAY "RL LOCK " RL-ST
           OPEN INPUT RL
           DISPLAY "RL OPENED AGAIN"
           STOP RUN.
