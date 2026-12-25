      *>--- conformance-case
      *> id: g2rd01_read_into_own_record_area
      *> rules: [2002-SR-14.8.29.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2rd01_read_into_own_record_area-control
      *> source-format: fixed
      *>---
      *> §2002:14.8.29.2 SR2: "The storage area associated with
      *> identifier-1 and the record area associated with file-name-1
      *> shall not be the same storage area." §2002:14.8.29.3 GR3: the
      *> records of one file "automatically share the same record area
      *> in storage", so R2, the second record of G2F, is the record
      *> area of G2F as much as R1 is. Both records are alphanumeric,
      *> so the INTO phrase is allowed by §2002:14.8.29.2 SR1 b), and
      *> SR2 is the only rule the marked statement breaks. A compiler
      *> that compares the name of identifier-1 with the first record
      *> only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2RD01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G2F ASSIGN TO "G2RD01.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  G2F.
       01  R1 PIC X(4).
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT G2F
           MOVE "AAAA" TO R1
           WRITE R1
           CLOSE G2F
           OPEN INPUT G2F
<<         READ G2F INTO R2 AT END DISPLAY "EOF" END-READ
           DISPLAY R1
           CLOSE G2F
           STOP RUN.
