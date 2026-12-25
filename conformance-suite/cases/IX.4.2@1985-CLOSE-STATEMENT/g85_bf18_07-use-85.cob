      *>--- conformance-case
      *> id: g85_bf18_07-use-85
      *> rules: [1985-GR-IX.4.2.4-7, 1985-SR-IX.4.2.3-1,
      *>    1985-GR-IX.1.3.4-p1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.2.4 GR7: "If more than one file-name-1 is specified
      *> in a CLOSE statement, the result of executing this CLOSE
      *> statement is the same as if a separate CLOSE statement had
      *> been written for each file-name-1 in the same order as
      *> specified in the CLOSE statement." §1985:IX.4.2.3 SR1: "The
      *> files referenced in the CLOSE statement need not all have the
      *> same organization or access." One CLOSE names files of three
      *> organizations and four access modes (all status 00). In the
      *> last CLOSE the first name is closed before the second is
      *> tried: the first (status 00) is already closed when the
      *> second, a file that is not open, ends with status 42 and its
      *> USE procedure shows both. A use-ends-run test (kb/Work
      *> PB6888): the one critical status is shown inside the USE
      *> procedure, which ends the run unit with STOP RUN, so what the
      *> implementor does after a critical status (§1985:IX.1.3.4)
      *> decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB688808.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XD ASSIGN TO "PB688808A.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS XD-KEY
               FILE STATUS IS ST1.
           SELECT XR ASSIGN TO "PB688808B.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS RANDOM
               RECORD KEY IS XR-KEY
               FILE STATUS IS ST2.
           SELECT XS ASSIGN TO "PB688808C.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS XS-KEY
               FILE STATUS IS ST3.
           SELECT RL ASSIGN TO "PB688808D.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST4.
           SELECT SQ ASSIGN TO "PB688808E.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST5.
           SELECT FA ASSIGN TO "PB688808F.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS FA-KEY
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  XD.
       01  XD-REC.
           05  XD-KEY PIC XX.
           05  XD-VAL PIC X(4).
       FD  XR.
       01  XR-REC.
           05  XR-KEY PIC XX.
           05  XR-VAL PIC X(4).
       FD  XS.
       01  XS-REC.
           05  XS-KEY PIC XX.
           05  XS-VAL PIC X(4).
       FD  RL.
       01  RL-REC PIC X(4).
       FD  SQ.
       01  SQ-REC PIC X(4).
       FD  FA.
       01  FA-REC.
           05  FA-KEY PIC XX.
           05  FA-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  ST4 PIC XX.
       01  ST5 PIC XX.
       01  STA PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       FA-PARA.
           DISPLAY "USE-A " STA
               " XD=" ST1
               " XR=" ST2.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT XD XR XS RL SQ.
           MOVE "01AAAA" TO XD-REC.
           WRITE XD-REC INVALID KEY DISPLAY "XD INVALID".
           MOVE "02BBBB" TO XR-REC.
           WRITE XR-REC INVALID KEY DISPLAY "XR INVALID".
           MOVE "03CCCC" TO XS-REC.
           WRITE XS-REC INVALID KEY DISPLAY "XS INVALID".
           MOVE "DDDD" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "RL INVALID".
           MOVE "EEEE" TO SQ-REC.
           WRITE SQ-REC.
           MOVE "99" TO ST1 ST2 ST3 ST4 ST5.
           CLOSE SQ XS XD RL XR.
           DISPLAY "CLOSE-1 " ST5 " " ST3 " " ST1 " " ST4 " " ST2.
           OPEN INPUT XD XR XS RL SQ.
           DISPLAY "REOPEN " ST1 " " ST2 " " ST3 " " ST4 " " ST5.
           MOVE "99" TO ST1 ST2 ST3 ST4 ST5.
           CLOSE XR RL XD XS SQ.
           DISPLAY "CLOSE-2 " ST2 " " ST4 " " ST1 " " ST3 " " ST5.
           OPEN INPUT XD.
           OPEN INPUT XR.
           MOVE "99" TO STA ST1 ST2.
           CLOSE XR FA.
           STOP RUN.
