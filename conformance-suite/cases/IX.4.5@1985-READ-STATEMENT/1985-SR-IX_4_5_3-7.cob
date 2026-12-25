      *>--- conformance-case
      *> id: 1985-SR-IX_4_5_3-7
      *> rules: [1985-SR-IX.4.5.3-7, 1985-GR-IX.4.5.4-10]
      *> flag: {kind: syntax, at: [85], why: "the statement and the absence of declaratives are in the program"}
      *> control: 1985-SR-IX_4_5_3-7-control
      *> source-format: fixed
      *>---
      *> §1985:IX.4.5.3 SR7: "The INVALID KEY phrase or the AT END
      *> phrase must be specified if no applicable USE AFTER STANDARD
      *> EXCEPTION procedure is specified for file-name-1";
      *> §1985:IX.4.5.4 GR10 executes the USE procedure when the AT END
      *> phrase is absent. The program has no declaratives. The
      *> sequential READ of the indexed file has no AT END phrase. The
      *> line marked << is the violation; the control
      *> 1985-SR-IX_4_5_3-7-control has a legal one there.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85D2F.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT X ASSIGN TO "E85D2F.DAT"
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
           WRITE X-R INVALID KEY DISPLAY "INVALID".
           CLOSE X.
           OPEN INPUT X.
<<         READ X.
           DISPLAY X-R.
           CLOSE X.
           STOP RUN.
