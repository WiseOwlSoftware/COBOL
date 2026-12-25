      *>--- conformance-case
      *> id: start_length_not_positive
      *> rules: [GR-14.9.41.4-14, 2014-GR-14.9.37.3-14,
      *>    2014-FMT-14.9.37.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Fails if a length that is zero, negative or greater than the
      *> key positions the file.
      *> §2023:14.9.41.4 GR14 (§2014:14.9.37.3 GR14): "If
      *> arithmetic-expression-1 does not evaluate to a positive nonzero
      *> integer that is less than or equal to the length of the
      *> associated key", the status is 23 and the invalid key condition
      *> exists.
      *> The key has four characters and the file has the record AB01,
      *> which every accepted length would find.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLENNEG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "stlenneg.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS K
               FILE STATUS IS S.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R.
          05 K PIC X(4).
       WORKING-STORAGE SECTION.
       01 S PIC XX.
       01 L PIC S9 VALUE -1.
       PROCEDURE DIVISION.
       M-P.
           OPEN OUTPUT F
           MOVE "AB01" TO K
           WRITE R
           CLOSE F
           OPEN INPUT F
           MOVE "AB01" TO K
           PERFORM TRY 3 TIMES
           START F KEY IS EQUAL TO K WITH LENGTH 5
               INVALID KEY DISPLAY "5: INVALID " S
               NOT INVALID KEY DISPLAY "5: FOUND " S
           END-START
           START F KEY IS EQUAL TO K WITH LENGTH 1 - 3
               INVALID KEY DISPLAY "1 - 3: INVALID " S
               NOT INVALID KEY DISPLAY "1 - 3: FOUND " S
           END-START
           CLOSE F
           STOP RUN.
       TRY.
           START F KEY IS EQUAL TO K WITH LENGTH L
               INVALID KEY DISPLAY "L: INVALID " S
               NOT INVALID KEY DISPLAY "L: FOUND " S
           END-START
           ADD 1 TO L.
