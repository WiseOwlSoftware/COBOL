      *>--- conformance-case
      *> id: merge-giving-files-in-one-same-area
      *> rules: [SR-14.9.24.3-11, 2014-SR-14.9.23.2-11,
      *>    2002-SR-14.8.23.2-11]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-giving-files-in-one-same-area-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR11: "No pair of file-names in a MERGE
      *> statement may be specified in the same SAME AREA, SAME SORT
      *> AREA, or SAME SORT-MERGE AREA clause." The rule is SR11 of
      *> §2014:14.9.23.2 and §2002:14.8.23.2 too. F3 and F4, the files
      *> of the GIVING phrase, are in one SAME AREA clause.
      *> Fails if the files of the GIVING phrase are exempt from every
      *> SAME clause, and not from SAME RECORD AREA alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSA4.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGSA4s.tmp".
           SELECT F1 ASSIGN TO "MRGSA41.dat".
           SELECT F2 ASSIGN TO "MRGSA42.dat".
           SELECT F3 ASSIGN TO "MRGSA43.dat".
           SELECT F4 ASSIGN TO "MRGSA44.dat".
       I-O-CONTROL.
           SAME AREA FOR F3 F4.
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
