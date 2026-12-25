      *>--- conformance-case
      *> id: delete-invalid-key-access-mode-omitted-ok
      *> rules: [SR-14.9.10.3-2, 2014-SR-14.9.9.2-2,
      *>    2002-SR-14.8.9.2-2, 1985-SR-IX.4.3.3-1]
      *> accept: {from: 85}
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> The control of delete-invalid-key-access-mode-omitted: the
      *> same statement without the INVALID KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELAMO-C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "delamo.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "AAAA" TO REC
           WRITE REC INVALID KEY CONTINUE END-WRITE
           CLOSE F
           OPEN I-O F
           READ F AT END CONTINUE END-READ
           DELETE F RECORD END-DELETE
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
