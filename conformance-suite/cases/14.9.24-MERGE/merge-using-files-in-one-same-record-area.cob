      *>--- conformance-case
      *> id: merge-using-files-in-one-same-record-area
      *> rules: [SR-14.9.24.3-11, 2014-SR-14.9.23.2-11,
      *>    2002-SR-14.8.23.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-using-files-in-one-same-record-area-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR11: "The only file-names in a MERGE statement
      *> that may be specified in the same SAME RECORD AREA clause are
      *> those associated with the GIVING phrase." The rule is SR11 of
      *> §2014:14.9.23.2 and §2002:14.8.23.2 too. F1 and F2, the files
      *> of the USING phrase, are in one SAME RECORD AREA clause.
      *> Fails if the clause is refused only when it has a file of the
      *> USING phrase together with one of the GIVING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSR4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGSR4s.tmp".
           SELECT F1 ASSIGN TO "MRGSR41.dat".
           SELECT F2 ASSIGN TO "MRGSR42.dat".
           SELECT F3 ASSIGN TO "MRGSR43.dat".
           SELECT F4 ASSIGN TO "MRGSR44.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR F1 F2.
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
<<         MERGE SW ASCENDING KEY SK USING F1 F2 GIVING F3 F4.
           DISPLAY "DONE".
           STOP RUN.
