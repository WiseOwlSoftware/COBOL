      *>--- conformance-case
      *> id: 1985-SR-VIII_4_5_3-5-control
      *> rules: [1985-SR-VIII.4.5.3-5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR5: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1."
      *> The program without the violation; the control of
      *> 1985-SR-VIII_4_5_3-5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DRSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "S7DRSC.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  L.
       01  L-R PIC X(4).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT L.
           MOVE "REL1" TO L-R.
           WRITE L-R INVALID KEY DISPLAY "INVALID".
           CLOSE L.
           OPEN INPUT L.
           READ L AT END DISPLAY "EARLY END".
           DISPLAY L-R.
           CLOSE L.
           STOP RUN.
