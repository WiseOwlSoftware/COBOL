      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-1
      *> rules: [2002-SR-12.2.6.2-1, 2002-FMT-12.2.6.1]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR1: "At the outer level of a source unit that
      *> defines a class, the CURSOR and CRT STATUS clauses shall not
      *> be specified." The legal side: the two clauses stand in a
      *> program definition, where they are allowed. The tests
      *> 2002-SR-12_2_6_2-1-2 and 2002-SR-12_2_6_2-1-3 hold the
      *> refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRTPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS WS-CURSOR
           CRT STATUS IS WS-CRT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-CURSOR PIC 9(6) VALUE 1001.
       01 WS-CRT PIC X(4) VALUE "0000".
       PROCEDURE DIVISION.
           DISPLAY WS-CRT
           DISPLAY "CURSOR AND CRT STATUS OK"
           STOP RUN.
