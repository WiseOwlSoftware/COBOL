      *>--- conformance-case
      *> id: rewrite-indexed-sequential-no-invalid-key-85
      *> rules: [1985-SR-IX.4.6.3-3]
      *> flag: {kind: syntax, at: [85], why: "the REWRITE statement
      *>    is in the program, and declaratives are not"}
      *> control: rewrite-indexed-sequential-no-invalid-key-85-control
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.3 SR3: "The INVALID KEY phrase must be specified
      *> in the REWRITE statement for indexed files for which an
      *> appropriate USE AFTER STANDARD EXCEPTION procedure is not
      *> specified." The program has no declaratives, and the
      *> REWRITE statement has no INVALID KEY phrase. The access mode is
      *> sequential; the rule for indexed files names no access mode.
      *> Fails if the phrase is asked for in the random and dynamic
      *> access modes only, as the rule for relative files does.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85RIS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RWISEQ.DAT"
               ORGANIZATION IS INDEXED ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 K PIC X(4).
           05 V PIC X(3).
       WORKING-STORAGE SECTION.
       01  W PIC X(7).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           MOVE "0001OLD" TO R.
           WRITE R INVALID KEY DISPLAY "WRITE FAILED".
           CLOSE F.
           OPEN I-O F.
           READ F AT END DISPLAY "NO RECORD".
           MOVE "NEW" TO V.
<<         REWRITE R.
           CLOSE F.
           OPEN INPUT F.
           READ F INTO W AT END DISPLAY "NO RECORD".
           CLOSE F.
           DISPLAY W.
           STOP RUN.
