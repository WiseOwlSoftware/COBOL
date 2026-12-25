      *>--- conformance-case
      *> id: start-with-use-of-another-file-indexed-85
      *> rules: [1985-SR-IX.4.7.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: start-with-use-of-another-file-indexed-85-control
      *>---
      *> §1985:IX.4.7.3 SR3:
      *> "The INVALID KEY phrase must be specified if no applicable USE
      *> AFTER STANDARD EXCEPTION procedure is specified for
      *> file-name-1."
      *> The one USE procedure of the program is for G, another file. A
      *> compiler that any USE procedure satisfies accepts the marked
      *> START.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STUOFI.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "STUOFI.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY.
           SELECT G ASSIGN TO "STUOFIG.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G.
       01  G-REC PIC X(4).
       FD  F1.
       01  IX-REC.
           05 IX-KEY PIC X(4).
           05 IX-VAL PIC X(4).
       WORKING-STORAGE SECTION.
       01  RK PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON G.
       D1-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F1
           CLOSE F1
           OPEN INPUT F1
           MOVE "AAAA" TO IX-KEY
<<         START F1 KEY IS = IX-KEY
           CLOSE F1
           DISPLAY "DONE"
           STOP RUN.
