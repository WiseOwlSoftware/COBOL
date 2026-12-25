      *>--- conformance-case
      *> id: 1985-SR-VIII_2_4_3-5
      *> rules: [1985-SR-VIII.2.4.3-5]
      *> flag: {kind: syntax, at: [85], conflict: "the ACCESS MODE
      *>    clause of F1 has no RELATIVE KEY phrase, and a START
      *>    statement references F1"}
      *> control: 1985-SR-VIII_2_4_3-5-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.4.3 SR5: "If a relative file is referenced by a
      *> START statement, the RELATIVE KEY phrase within the ACCESS
      *> MODE clause must be specified for that file." The START
      *> statement references F1, whose ACCESS MODE clause has no
      *> RELATIVE KEY phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BPF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BPF1.DAT"
               ORGANIZATION IS RELATIVE
<<             ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "FIRST" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F1.
           OPEN INPUT F1.
           MOVE 1 TO RK.
<<         START F1 INVALID KEY DISPLAY "NOT FOUND".
           READ F1 AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
