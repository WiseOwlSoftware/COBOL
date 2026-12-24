      *>--- conformance-case
      *> id: pb8160_retry_forever_free_positions
      *> rules: [SR-8.10-T2.4, 2002-SR-8.10-T1.18, 2014-SR-8.10-T1.24]
      *> accept: {from: 2002}
      *> requires: [A.4.7]
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: RETRY FOREVER is the keyword;
      *> after FOR and inside parentheses the RETRY phrase prints no
      *> FOREVER, so the word is the data item. No conflict exists, so
      *> each WRITE succeeds at once.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F-1 ASSIGN TO "pb8160q.dat"
               ORGANIZATION IS SEQUENTIAL FILE STATUS IS FS-1.
       DATA DIVISION.
       FILE SECTION.
       FD  F-1.
       01  R-1 PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS-1 PIC XX.
       01  FOREVER PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F-1
           WRITE R-1 FROM "ABCD" RETRY FOREVER
           DISPLAY FS-1
           WRITE R-1 FROM "ABCD" RETRY FOR FOREVER SECONDS
           DISPLAY FS-1
           WRITE R-1 FROM "ABCD" RETRY (FOREVER) TIMES
           DISPLAY FS-1
           CLOSE F-1
           STOP RUN.
