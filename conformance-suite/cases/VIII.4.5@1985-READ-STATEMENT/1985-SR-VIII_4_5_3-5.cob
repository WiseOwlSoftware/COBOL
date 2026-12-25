      *>--- conformance-case
      *> id: 1985-SR-VIII_4_5_3-5
      *> rules: [1985-SR-VIII.4.5.3-5, 1985-GR-VIII.4.5.4-10]
      *> flag: {kind: syntax, at: [85], why: "the statement and the
      *>    absence of declaratives are in the program"}
      *> control: 1985-SR-VIII_4_5_3-5-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR5: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1."
      *> The sequential READ of the relative file has no AT END phrase,
      *> and the program has no declaratives. The line marked << is the
      *> violation; the control 1985-SR-VIII_4_5_3-5-control has the
      *> phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7DRSF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "S7DRSF.DAT"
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
<<         READ L.
           DISPLAY L-R.
           CLOSE L.
           STOP RUN.
