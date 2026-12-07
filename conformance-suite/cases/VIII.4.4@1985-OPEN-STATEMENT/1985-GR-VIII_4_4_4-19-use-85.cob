      *>--- conformance-case
      *> id: 1985-GR-VIII_4_4_4-19-use-85
      *> rules: [1985-GR-VIII.4.4.4-19]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_4_4_4-19. §1985:VIII.4.4.4 GR19: "If the execution of the OPEN statement
      *> is unsuccessful, the physical file is not affected and the following actions take place in the following order: a. A value
      *> is placed in the I-O status associated with file-name to indicate the condition that caused the OPEN statement to be
      *> unsuccessful. b. Any applicable USE AFTER EXCEPTION procedure is executed." The OPEN INPUT of the absent RA-FILE is
      *> unsuccessful (35, the one critical status of the run); the status is still ?? before the OPEN and 35 in the USE procedure
      *> (a before b), which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:VIII.4.4.4 GR19 (THE OPEN STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85C8U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RA-FILE ASSIGN TO "w85c8-a.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS A-STATUS.
           SELECT RB-FILE ASSIGN TO "w85c8-b.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS B-KEY
               FILE STATUS IS B-STATUS.
       DATA DIVISION.
       FILE SECTION.
       FD  RA-FILE.
       01  RA-REC PIC X(8).
       FD  RB-FILE.
       01  RB-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01  A-STATUS PIC XX VALUE "??".
       01  B-STATUS PIC XX VALUE "??".
       01  B-KEY PIC 9(4) VALUE 1.
       01  USE-COUNT PIC 9 VALUE ZERO.
       01  USE-COUNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       A-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RA-FILE.
       A-ERR-1.
           ADD 1 TO USE-COUNT.
           DISPLAY "USE ON RA-FILE STATUS " A-STATUS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-ABSENT.
           DISPLAY "STATUS BEFORE " A-STATUS.
           OPEN INPUT RA-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
