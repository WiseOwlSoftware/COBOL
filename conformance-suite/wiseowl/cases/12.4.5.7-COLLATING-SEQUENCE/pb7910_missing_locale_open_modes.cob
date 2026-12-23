      *>--- conformance-case
      *> id: pb7910_missing_locale_open_modes
      *> rules: [GR-8.2.1-p11, GR-12.4.5.7.4-1, GR-14.9.27.4-25,
      *>     GR-14.6.13.1.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> WiseOwl COBOL's determination D-KEY-LOCALE (docs/conformance)
      *> for an indexed file whose key sequence names a locale that is
      *> not available (§2023:8.2.1, §2023:12.4.5.7.4 GR1).
      *> UNCHECKED (§2023:14.6.13.1.3 GR8, the implementor's): the OPEN
      *> is successful, the keys are in the order of the root locale
      *> ("a" before "B", which native order reverses), and the open
      *> file keeps that sequence: a WRITE with the checking on raises
      *> nothing.
      *> CHECKED: every OPEN that creates the file or finds it is
      *> unsuccessful with 30, set before the declarative runs, the
      *> file as it was; never 39, although the file was created with
      *> the checking off, and never 00. An OPEN of an absent file
      *> needs no sequence: 35, or 05 for an OPTIONAL file opened
      *> INPUT; an OPTIONAL file opened I-O or EXTEND would be created:
      *> 30, and it stays absent (the INPUT after them is still 05).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7910B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET BAD IS LOCALE XX
           LOCALE XX IS "xx-NOWHERE".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IX ASSIGN TO "PB7910B"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC RECORD KEY IS IX-K
               COLLATING SEQUENCE OF IX-K IS BAD
               FILE STATUS IS FS.
           SELECT EX ASSIGN TO "PB7910B"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS EX-K
               COLLATING SEQUENCE OF EX-K IS BAD
               FILE STATUS IS FS.
           SELECT OPTIONAL OX ASSIGN TO "PB7910BO"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS OX-K
               COLLATING SEQUENCE OF OX-K IS BAD
               FILE STATUS IS FS.
           SELECT NX ASSIGN TO "PB7910BN"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL RECORD KEY IS NX-K
               COLLATING SEQUENCE OF NX-K IS BAD
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD IX.
       01 IXR.
          02 IX-K PIC X(2).
          02 IX-D PIC X(2).
       FD EX.
       01 EXR.
          02 EX-K PIC X(2).
          02 EX-D PIC X(2).
       FD OX.
       01 OXR.
          02 OX-K PIC X(2).
          02 OX-D PIC X(2).
       FD NX.
       01 NXR.
          02 NX-K PIC X(2).
          02 NX-D PIC X(2).
       WORKING-STORAGE SECTION.
       01 FS PIC XX VALUE "??".
       01 DONE PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
       H-P.
           DISPLAY "  HANDLED " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
       >>TURN EC-LOCALE-MISSING CHECKING OFF
           OPEN OUTPUT IX
           DISPLAY "UNCHECKED OUTPUT " FS
           MOVE "B" TO IX-K
           MOVE "1" TO IX-D
           WRITE IXR
           DISPLAY "UNCHECKED WRITE " FS
       >>TURN EC-LOCALE-MISSING CHECKING ON
           MOVE "a" TO IX-K
           MOVE "2" TO IX-D
           MOVE "??" TO FS
           WRITE IXR
           DISPLAY "CHECKED WRITE " FS
           CLOSE IX
           MOVE "??" TO FS
           DISPLAY "OUTPUT"
           OPEN OUTPUT IX
           DISPLAY "  AFTER " FS
           MOVE "??" TO FS
           DISPLAY "INPUT"
           OPEN INPUT IX
           DISPLAY "  AFTER " FS
           MOVE "??" TO FS
           DISPLAY "I-O"
           OPEN I-O IX
           DISPLAY "  AFTER " FS
           MOVE "??" TO FS
           DISPLAY "EXTEND"
           OPEN EXTEND EX
           DISPLAY "  AFTER " FS
           DISPLAY "ABSENT INPUT"
           OPEN INPUT NX
           DISPLAY "  AFTER " FS
           DISPLAY "OPTIONAL INPUT"
           OPEN INPUT OX
           DISPLAY "  AFTER " FS
           CLOSE OX
           DISPLAY "OPTIONAL I-O"
           OPEN I-O OX
           DISPLAY "  AFTER " FS
           DISPLAY "OPTIONAL EXTEND"
           OPEN EXTEND OX
           DISPLAY "  AFTER " FS
           DISPLAY "OPTIONAL INPUT"
           OPEN INPUT OX
           DISPLAY "  AFTER " FS
           CLOSE OX
       >>TURN EC-LOCALE-MISSING CHECKING OFF
           OPEN INPUT IX
           DISPLAY "UNCHECKED INPUT " FS
           PERFORM UNTIL DONE = "Y"
               READ IX NEXT RECORD
                   AT END MOVE "Y" TO DONE
                   NOT AT END DISPLAY "  " IXR
               END-READ
           END-PERFORM
           CLOSE IX
           DISPLAY "END"
           STOP RUN.
