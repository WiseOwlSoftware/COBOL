      *>--- conformance-case
      *> id: merge-giving-file-repeated
      *> rules: [SR-14.9.24.3-7, 2014-SR-14.9.23.2-7,
      *>    2002-SR-14.8.23.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-giving-file-repeated-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR7: "File-names shall not be repeated within
      *> the MERGE statement." The rule is SR7 of §2014:14.9.23.2 and
      *> §2002:14.8.23.2 too. F3 is written twice in the GIVING phrase.
      *> Fails if the files of the USING phrase are compared with each
      *> other and with those of the GIVING phrase, but these not with
      *> each other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGG2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGG2s.tmp".
           SELECT F1 ASSIGN TO "MRGGG21.dat".
           SELECT F2 ASSIGN TO "MRGGG22.dat".
           SELECT F3 ASSIGN TO "MRGGG23.dat".
           SELECT F4 ASSIGN TO "MRGGG24.dat".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05 SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       FD  F4.
       01  R4 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3 F3.
           DISPLAY "DONE".
           STOP RUN.
