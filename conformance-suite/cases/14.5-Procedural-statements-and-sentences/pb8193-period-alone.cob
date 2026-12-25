      *>--- conformance-case
      *> id: pb8193-period-alone
      *> rules: [1985-SR-IV.6.4.1.2-p4, 2002-SR-14.4-p6,
      *>    2014-SR-14.5-p6, SR-14.5.1-p6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb8193-period-alone-control
      *> source-format: fixed
      *>---
      *> §2023:14.5.1 (§2002:14.4, §2014:14.5): "A sentence is a
      *> sequence of one or more procedural statements, the last of
      *> which is terminated by a separator period."
      *> A period stands alone on its line after a sentence. It ends no
      *> statement, and a sentence has at least one. A compiler that
      *> takes it for an empty sentence accepts it. (kb/Work PB8193)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PRDALONE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY C.
<<         .
           STOP RUN.
