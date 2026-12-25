      *>--- conformance-case
      *> id: open_two_files_in_an_inline_perform
      *> rules: [SR-14.9.27.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.3 SR3: "An OPEN statement that specifies
      *> file-name-1 more than once shall not be specified in
      *> imperative-statement-1 of an exception-checking PERFORM
      *> statement." A PERFORM statement without a WHEN phrase checks
      *> no exception, so the OPEN statement of two files is allowed in
      *> it: both are open, status 00. A compiler that refuses such an
      *> OPEN in every in-line PERFORM does not translate the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A3OIP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A3OIP1.DAT" FILE STATUS IS S1.
           SELECT F2 ASSIGN TO "A3OIP2.DAT" FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       FD  F2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  S1 PIC XX.
       01  S2 PIC XX.
       PROCEDURE DIVISION.
       P1.
           PERFORM 1 TIMES
               OPEN OUTPUT F1 F2
           END-PERFORM
           DISPLAY "OPEN " S1 " " S2
           CLOSE F1 F2
           STOP RUN.
