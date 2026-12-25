      *>--- conformance-case
      *> id: merge-file-and-using-file-in-one-same-record-area
      *> rules: [SR-14.9.24.3-11, 2014-SR-14.9.23.2-11,
      *>    2002-SR-14.8.23.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-using-files-in-one-same-record-area-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR11: "The only file-names in a MERGE statement
      *> that may be specified in the same SAME RECORD AREA clause are
      *> those associated with the GIVING phrase." The rule is SR11 of
      *> §2014:14.9.23.2 and §2002:14.8.23.2 too. SW, the
      *> sort-merge file, and F1, a file of the USING phrase, are in
      *> one SAME RECORD AREA clause.
      *> Fails if only the files of the USING and GIVING phrases are
      *> looked up in the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSR6.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGSR6s.tmp".
           SELECT F1 ASSIGN TO "MRGSR61.dat".
           SELECT F2 ASSIGN TO "MRGSR62.dat".
           SELECT F3 ASSIGN TO "MRGSR63.dat".
           SELECT F4 ASSIGN TO "MRGSR64.dat".
       I-O-CONTROL.
           SAME RECORD AREA FOR SW F1.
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
