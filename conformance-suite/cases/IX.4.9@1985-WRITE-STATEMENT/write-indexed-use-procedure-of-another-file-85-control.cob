      *>--- conformance-case
      *> id: write-indexed-use-procedure-of-another-file-85-control
      *> rules: [1985-SR-IX.4.9.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.3 SR3: "The INVALID KEY phrase must be specified
      *> if an applicable USE AFTER STANDARD EXCEPTION procedure is not
      *> specified for the associated file-name." The control of
      *> write-indexed-use-procedure-of-another-file-85: the USE
      *> statement names F1, so the WRITE of the record of F1 may omit
      *> the phrase. No exception occurs, so the USE procedure does not
      *> run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WUSEIC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "wuseic1.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K1.
           SELECT F2 ASSIGN TO "wuseic2.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS K2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05 K1 PIC X(2).
           05 V1 PIC X(2).
       FD  F2.
       01  F2-REC.
           05 K2 PIC X(2).
           05 V2 PIC X(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       ERR-S SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F1.
       ERR-P.
           DISPLAY "USE PROCEDURE".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           MOVE "K2BB" TO F2-REC.
           WRITE F2-REC INVALID KEY DISPLAY "F2 INVALID KEY".
           MOVE "K1AA" TO F1-REC.
           WRITE F1-REC.
           CLOSE F1 F2.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
