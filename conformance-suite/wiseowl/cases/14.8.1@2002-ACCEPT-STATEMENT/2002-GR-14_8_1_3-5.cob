      *>--- conformance-case
      *> id: 2002-GR-14_8_1_3-5
      *> rules: [GR-14.9.1.4-5, 2002-GR-14.8.1.3-5, 2002-DOC-B.1-2]
      *> accept: {from: 2002}
      *> stdin: 2002-GR-14_8_1_3-5.txt
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.1.3 GR5: "The implementor shall specify the
      *> device that is used if the FROM option is not specified."
      *> WiseOwl COBOL's determination (docs/CONFORMANCE.md
      *> 2002-DOC-B.1-2, shared with DOC-A.1-2): the standard input.
      *> Each ACCEPT without FROM reads the next line of it.
      *> §2023:14.9.1.4 GR5 is the same rule for the FROM phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ACCNOFRM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5).
       01 B PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           ACCEPT A
           ACCEPT B
           DISPLAY "A=" A
           DISPLAY "B=" B
           STOP RUN.
