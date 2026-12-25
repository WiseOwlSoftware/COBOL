      *>--- conformance-case
      *> id: merge-giving-one-file-twice-85
      *> rules: [1985-SR-XI.4.1.3-7]
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-giving-one-file-twice-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR7: "File-names must not be repeated within
      *> the MERGE statement."
      *> G1 is written twice in the GIVING phrase. Fails if the files
      *> of USING are compared with each other and with those of GIVING,
      *> but the files of GIVING not with each other.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGG85.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGGG85S.TMP".
           SELECT F1 ASSIGN TO "MRGGG851.DAT".
           SELECT F2 ASSIGN TO "MRGGG852.DAT".
           SELECT G1 ASSIGN TO "MRGGG853.DAT".
           SELECT G2 ASSIGN TO "MRGGG854.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD  SW.
       01  SR.
           05  SK PIC 9(4).
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       FD  G1.
       01  T1 PIC X(4).
       FD  G2.
       01  T2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SW ASCENDING KEY SK
               USING F1 F2 GIVING G1 G1.
           DISPLAY "DONE".
           STOP RUN.
