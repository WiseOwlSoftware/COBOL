      *>--- conformance-case
      *> id: read-random-access-not-at-end
      *> rules: [2002-SR-14.8.29.2-6, 2014-SR-14.9.29.2-5,
      *>    SR-14.9.30.3-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: read-random-access-not-at-end-control
      *>---
      *> The leg of §2002:14.8.29.2 SR6, §2014:14.9.29.2 SR5,
      *> §2023:14.9.30.3 SR6: the NOT AT END phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDRAO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdrao.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01 K PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F.
           CLOSE F.
           OPEN INPUT F.
<<         READ F NOT AT END CONTINUE END-READ.
           CLOSE F.
           DISPLAY "DONE".
           STOP RUN.
