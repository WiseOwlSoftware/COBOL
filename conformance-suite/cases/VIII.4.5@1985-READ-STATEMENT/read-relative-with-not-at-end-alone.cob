      *>--- conformance-case
      *> id: read-relative-with-not-at-end-alone
      *> rules: [1985-SR-VIII.4.5.3-5]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VIII_4_5_3-5-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.5.3 SR5: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1." The
      *> sequential READ has the NOT AT END phrase only, and the
      *> program has no declaratives. A compiler that is content with
      *> any conditional phrase accepts the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M18RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT L ASSIGN TO "M18RC.DAT"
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
<<         READ L NOT AT END DISPLAY "FOUND" END-READ.
           DISPLAY L-R.
           CLOSE L.
           STOP RUN.
