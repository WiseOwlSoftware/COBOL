      *>--- conformance-case
      *> id: pb7910_missing_locale_key_sequence_open
      *> rules: [GR-8.2.1-p11, GR-12.4.5.7.4-1, GR-14.9.27.4-25]
      *> accept: {from: 2002}
      *> requires: [A.3-41, A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.2.1 (§2002:8.2, §2014:8.2, the same words): "If the
      *> locale is not found during an operation requiring a locale,
      *> the EC-LOCALE-MISSING exception condition is set to exist and
      *> the operation is unsuccessful". The operation is the OPEN:
      *> §2023:12.4.5.7.4 GR1 "the collating sequence is set upon the
      *> successful execution of an OPEN statement that creates the
      *> physical file".
      *> §2023:9.1.13.1 the I-O status is set "prior to the execution
      *> of any applicable exception processing statements", so the
      *> declarative sees an unsuccessful status, never the ?? the
      *> program stored and never 00.
      *> §2023:14.9.27.4 GR25: an unsuccessful OPEN does not affect the
      *> physical file. LEG 1 fails if the OPEN succeeds or the status
      *> is stale; LEG 2 if the OPEN emptied the file it refused.
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7910A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET BAD IS LOCALE XX
           LOCALE XX IS "xx-NOWHERE".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PLAIN ASSIGN TO "PB7910A"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS PL-K
               FILE STATUS IS PS.
           SELECT IX ASSIGN TO "PB7910A"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IX-K
               COLLATING SEQUENCE OF IX-K IS BAD
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD PLAIN.
       01 PLR.
          02 PL-K PIC X(2).
          02 PL-D PIC X(2).
       FD IX.
       01 IXR.
          02 IX-K PIC X(2).
          02 IX-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       01 PS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           IF FS = "??" OR FS (1:1) = "0"
               DISPLAY "HANDLED, STATUS " FS
           ELSE
               DISPLAY "HANDLED, UNSUCCESSFUL"
           END-IF
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT PLAIN
           MOVE "bb" TO PL-K
           MOVE "1" TO PL-D
           WRITE PLR
           CLOSE PLAIN
           DISPLAY "LEG 1"
           OPEN OUTPUT IX
           DISPLAY "LEG 2"
           OPEN INPUT PLAIN
           MOVE "bb" TO PL-K
           READ PLAIN KEY IS PL-K
               INVALID KEY DISPLAY "LOST"
               NOT INVALID KEY DISPLAY "KEPT " PL-D
           END-READ
           CLOSE PLAIN
           DISPLAY "END"
           STOP RUN.
