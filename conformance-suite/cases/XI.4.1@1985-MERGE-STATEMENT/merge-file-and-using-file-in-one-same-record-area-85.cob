      *>--- conformance-case
      *> id: merge-file-and-using-file-in-one-same-record-area-85
      *> rules: [1985-SR-XI.4.1.3-8]
      *> flag: {kind: syntax, at: [85]}
      *> control: merge-file-and-using-file-in-one-same-record-area-85-control
      *> source-format: fixed
      *>---
      *> §1985:XI.4.1.3 SR8: "The only file-names in a MERGE statement
      *> that can be specified in the same SAME RECORD AREA clause are
      *> those associated with the GIVING phrase."
      *> The clause names SW, the sort-merge file, and F1, a file of the
      *> USING phrase. Fails if only the files of the USING and GIVING
      *> phrases are looked up in the clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "MRGSRWS.TMP".
           SELECT F1 ASSIGN TO "MRGSRW1.DAT".
           SELECT F2 ASSIGN TO "MRGSRW2.DAT".
           SELECT G1 ASSIGN TO "MRGSRW3.DAT".
           SELECT G2 ASSIGN TO "MRGSRW4.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR SW F1.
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
           MERGE SW ASCENDING KEY SK
<<             USING F1 F2 GIVING G1 G2.
           DISPLAY "DONE".
           STOP RUN.
