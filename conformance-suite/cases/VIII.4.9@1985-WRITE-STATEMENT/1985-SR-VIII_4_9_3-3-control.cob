      *>--- conformance-case
      *> id: 1985-SR-VIII_4_9_3-3-control
      *> rules: [1985-SR-VIII.4.9.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.9.3 SR3: "The INVALID KEY phrase must be
      *> specified if an applicable USE AFTER STANDARD EXCEPTION
      *> procedure is not specified for the associated file-name." The
      *> program without the violation; the control of
      *> 1985-SR-VIII_4_9_3-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BSC1.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1.
           MOVE "FIRST" TO F1-REC.
           WRITE F1-REC INVALID KEY DISPLAY "NOT WRITTEN".
           CLOSE F1.
           OPEN INPUT F1.
           READ F1 AT END DISPLAY "NO RECORD".
           DISPLAY F1-REC.
           CLOSE F1.
           STOP RUN.
