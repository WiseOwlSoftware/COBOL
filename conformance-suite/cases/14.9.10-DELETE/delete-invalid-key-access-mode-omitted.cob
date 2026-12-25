      *>--- conformance-case
      *> id: delete-invalid-key-access-mode-omitted
      *> rules: [SR-14.9.10.3-2, 2014-SR-14.9.9.2-2,
      *>    2002-SR-14.8.9.2-2, 1985-SR-IX.4.3.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: delete-invalid-key-access-mode-omitted-ok
      *> requires: [A.3-31, A.3-32]
      *> source-format: fixed
      *>---
      *> §2023:14.9.10.3 SR2 (§2014:14.9.9.2 SR2, §2002:14.8.9.2 SR2;
      *> §1985:IX.4.3.3 has the same rule): the INVALID KEY phrase
      *> "shall not be specified for a DELETE RECORD statement that
      *> references a file that is in sequential access mode". F has no
      *> ACCESS MODE clause, so sequential access is assumed. Fails if
      *> the check looks for a written ACCESS MODE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DELAMO.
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
<<         DELETE F RECORD INVALID KEY CONTINUE END-DELETE
           CLOSE F
           DISPLAY "DONE"
           STOP RUN.
