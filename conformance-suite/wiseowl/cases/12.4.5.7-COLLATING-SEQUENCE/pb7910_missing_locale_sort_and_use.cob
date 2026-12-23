      *>--- conformance-case
      *> id: pb7910_missing_locale_sort_and_use
      *> rules: [GR-8.2.1-p11, GR-12.4.5.7.4-1, GR-14.9.49.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 "If the locale is not found during an operation
      *> requiring a locale, the EC-LOCALE-MISSING exception condition
      *> is set to exist and the operation is unsuccessful".
      *> LEG 1: the implicit OPEN OUTPUT of a SORT's GIVING file whose
      *> key sequence names the missing locale is such an operation: a
      *> USE procedure for that file runs with its status set, 30 (this
      *> implementation's value, determination D-KEY-LOCALE), and not
      *> the exception-name's own procedure (§2023:14.9.49.4 GR3 a: the
      *> file's is selected first, "and no other declaratives are
      *> executed"). RESUME continues after the SORT at every edition
      *> (a fatal condition's procedure that completes normally ends the
      *> run unit, §2002:14.5.12.1.2 item 2, unless the SORT's own rules
      *> apply, §2023:14.6.13.1.3 item 2). No file is made: LEG 2 then finds it absent, 35.
      *> LEG 3: a SORT and a MERGE whose COLLATING SEQUENCE is the
      *> missing locale's raise the condition themselves; no file has a
      *> part in it, so the exception-name's procedure runs and the
      *> GIVING file keeps what it held.
      *> LEG 4: with the checking off the SORT orders by the root
      *> locale, "a" before "B".
       >>TURN EC-LOCALE-MISSING CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7910C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET BAD IS LOCALE XX
           LOCALE XX IS "xx-NOWHERE".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SRC ASSIGN TO "PB7910C1"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS PS.
           SELECT SRC2 ASSIGN TO "PB7910C2"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS PS.
           SELECT SRC3 ASSIGN TO "PB7910C6"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS PS.
           SELECT DST ASSIGN TO "PB7910C3"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS PS.
           SELECT IX ASSIGN TO "PB7910C4"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS IX-K
               COLLATING SEQUENCE OF IX-K IS BAD
               FILE STATUS IS FS.
           SELECT SF ASSIGN TO "PB7910C5".
       DATA DIVISION.
       FILE SECTION.
       FD SRC.
       01 SRC-R PIC X(4).
       FD SRC2.
       01 SRC2-R PIC X(4).
       FD SRC3.
       01 SRC3-R PIC X(4).
       FD DST.
       01 DST-R PIC X(4).
       FD IX.
       01 IXR.
          02 IX-K PIC X(2).
          02 IX-D PIC X(2).
       SD SF.
       01 SFR.
          02 SF-K PIC X(2).
          02 SF-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       01 PS PIC XX.
       01 DONE PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       F SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON IX.
       F-P.
           DISPLAY "  FILE PROCEDURE " FS
           RESUME AT NEXT STATEMENT.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "  NAME PROCEDURE"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT SRC
           MOVE "B 1 " TO SRC-R
           WRITE SRC-R
           MOVE "a 2 " TO SRC-R
           WRITE SRC-R
           CLOSE SRC
           OPEN OUTPUT SRC2
           MOVE "c 3 " TO SRC2-R
           WRITE SRC2-R
           CLOSE SRC2
           OPEN OUTPUT SRC3
           MOVE "d 4 " TO SRC3-R
           WRITE SRC3-R
           CLOSE SRC3
           OPEN OUTPUT DST
           MOVE "OLD " TO DST-R
           WRITE DST-R
           CLOSE DST
           DISPLAY "LEG 1"
           SORT SF ON ASCENDING KEY SF-K USING SRC2 GIVING IX
           DISPLAY "LEG 2"
           OPEN INPUT IX
           DISPLAY "  AFTER " FS
           DISPLAY "LEG 3"
           SORT SF ON ASCENDING KEY SF-K
               COLLATING SEQUENCE IS BAD
               USING SRC GIVING DST
           PERFORM SHOW-DST
           MERGE SF ON ASCENDING KEY SF-K
               COLLATING SEQUENCE IS BAD
               USING SRC2 SRC3 GIVING DST
           PERFORM SHOW-DST
           DISPLAY "LEG 4"
       >>TURN EC-LOCALE-MISSING CHECKING OFF
           SORT SF ON ASCENDING KEY SF-K
               COLLATING SEQUENCE IS BAD
               USING SRC GIVING DST
           PERFORM SHOW-DST
           DISPLAY "END"
           STOP RUN.
       SHOW-DST.
           MOVE "N" TO DONE
           OPEN INPUT DST
           PERFORM UNTIL DONE = "Y"
               READ DST
                   AT END MOVE "Y" TO DONE
                   NOT AT END DISPLAY "  " DST-R
               END-READ
           END-PERFORM
           CLOSE DST.
