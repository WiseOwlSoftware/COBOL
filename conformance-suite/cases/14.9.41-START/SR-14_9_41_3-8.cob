      *>--- conformance-case
      *> id: SR-14_9_41_3-8
      *> rules: [SR-14.9.41.3-8, 2014-SR-14.9.37.2-8]
      *> accept: {from: 2014}
      *> requires: [A.3-41]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.41.3 SR8 (SR8 of 2014 also): "If the LENGTH phrase is
      *> specified, file-name-1 shall reference a file with indexed
      *> organization." It does, so the phrase is allowed, and two characters
      *> of the key are compared: = finds AB01, > passes the AB keys to AC01.
      *> Fails if the compiler refuses the phrase, or if the whole key is
      *> compared (INVALID 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STLEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET SUITE-SEQUENCE IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "IDXLEN"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
               COLLATING SEQUENCE IS SUITE-SEQUENCE.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05 IDX-KEY  PIC X(4).
           05 IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
           OPEN OUTPUT IDX-FILE
           MOVE "AA01" TO IDX-KEY  MOVE "DATA" TO IDX-DATA
           WRITE IDX-REC
           MOVE "AB01" TO IDX-KEY
           WRITE IDX-REC
           MOVE "AB02" TO IDX-KEY
           WRITE IDX-REC
           MOVE "AC01" TO IDX-KEY
           WRITE IDX-REC
           CLOSE IDX-FILE
           OPEN INPUT IDX-FILE
           MOVE "ABZZ" TO IDX-KEY
           START IDX-FILE KEY = IDX-KEY WITH LENGTH 2
               INVALID KEY DISPLAY "INVALID 1"
               NOT INVALID KEY
                   READ IDX-FILE NEXT RECORD
                       AT END DISPLAY "EOF 1"
                       NOT AT END DISPLAY IDX-KEY
                   END-READ
           END-START
           MOVE "ABZZ" TO IDX-KEY
           START IDX-FILE KEY > IDX-KEY WITH LENGTH 2
               INVALID KEY DISPLAY "INVALID 2"
               NOT INVALID KEY
                   READ IDX-FILE NEXT RECORD
                       AT END DISPLAY "EOF 2"
                       NOT AT END DISPLAY IDX-KEY
                   END-READ
           END-START
           CLOSE IDX-FILE
           STOP RUN.
