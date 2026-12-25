      *>--- conformance-case
      *> id: 1985-SR-IX_4_9_3-3
      *> rules: [1985-SR-IX.4.9.3-3, 1985-GR-IX.1.3.5-3]
      *> flag: {kind: syntax, at: [85], why: "the statement and the absence of declaratives are in the program"}
      *> control: 1985-SR-IX_4_9_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.9.3 SR3: "The INVALID KEY phrase must be specified
      *> if an applicable USE AFTER STANDARD EXCEPTION procedure is not
      *> specified for the associated file-name"; §1985:IX.1.3.5 GR3
      *> asks the same of a program whose statement may give the
      *> invalid key condition. The program has no declaratives. The
      *> WRITE of the indexed file has no INVALID KEY phrase. The line
      *> marked << is the violation; the control
      *> 1985-SR-IX_4_9_3-3-control has a legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D1F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85D1F.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS X-K.
       DATA DIVISION.
       FILE SECTION.
       FD  X.
       01  X-R.
           05 X-K PIC X(2).
           05 X-V PIC X(2).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT X.
           MOVE "K1V1" TO X-R.
<<         WRITE X-R.
           CLOSE X.
           OPEN INPUT X.
           READ X AT END DISPLAY "EARLY END".
           DISPLAY X-R.
           CLOSE X.
           STOP RUN.
