      *>--- conformance-case
      *> id: random-read-with-an-exception-other-than-invalid-key-85
      *> rules: [1985-GR-VIII.4.5.4-11]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.4 GR11: "If neither an at end nor an invalid key
      *> condition occurs during the execution of a READ statement, the
      *> AT END phrase or the INVALID KEY phrase is ignored, if
      *> specified", and b: for another exception condition "control is
      *> transferred according to rules of the USE statement following
      *> the execution of any USE AFTER EXCEPTION procedure".
      *> The first random READ finds no record 2: the invalid key
      *> condition, so its phrase runs and the USE procedure does not.
      *> The second is attempted on the file open in the output mode,
      *> status 47 (§1985:VIII.1.3.4), no invalid key condition: neither
      *> phrase runs and the USE procedure does. It ends the run unit,
      *> so nothing is left to the implementor after the critical
      *> status.
      *> Fails if the INVALID KEY phrase takes every exception of a
      *> random READ, or keeps the USE procedure from running.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S1RRD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REL-F ASSIGN TO "P7S1RRD.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS RK
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  REL-F.
       01  R-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RK PIC 9(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       R-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REL-F.
       R-ERR-P.
           DISPLAY "USE " FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT REL-F.
           MOVE 1 TO RK.
           MOVE "AAAA" TO R-REC.
           WRITE R-REC INVALID KEY DISPLAY "WRITE INVALID".
           CLOSE REL-F.
           OPEN INPUT REL-F.
           MOVE 2 TO RK.
           READ REL-F
               INVALID KEY DISPLAY "ABSENT INVALID KEY " FS
               NOT INVALID KEY DISPLAY "ABSENT NOT INVALID KEY " FS
           END-READ.
           CLOSE REL-F.
           OPEN OUTPUT REL-F.
           MOVE 1 TO RK.
           READ REL-F
               INVALID KEY DISPLAY "OUTPUT INVALID KEY " FS
               NOT INVALID KEY DISPLAY "OUTPUT NOT INVALID KEY " FS
           END-READ.
           DISPLAY "AFTER THE READ".
           STOP RUN.
