      *>--- conformance-case
      *> id: l1c16-io-control-before-file-control
      *> rules: [FMT-12.4.2, 2014-FMT-12.4.1, 2002-FMT-12.3.1,
      *>    1985-FMT-IV.6.2.3.1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: l1c16-io-control-before-file-control-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.2 (§2014:12.4.1, §2002:12.3.1) prints the
      *> file-control paragraph before the i-o-control paragraph, and
      *> §2023:5.2.1 says that what a format holds "shall be written in
      *> the compilation group in the sequence given in the general
      *> format". §1985:IV.6.2.3: the format of the sections and
      *> paragraphs in the Environment Division "defines the order of
      *> presentation in the source program".
      *> Each of the two paragraphs is valid; the marked one follows
      *> the i-o-control paragraph. The control has them in the printed
      *> order. Fails if the paragraphs are taken in any order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C16N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
           SAME RECORD AREA FOR F2 F3.
<<     FILE-CONTROL.
           SELECT F2 ASSIGN TO "L1C16N2.DAT"
               ORGANIZATION IS SEQUENTIAL.
           SELECT F3 ASSIGN TO "L1C16N3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F2.
       01  R2 PIC X(4).
       FD  F3.
       01  R3 PIC X(4).
       PROCEDURE DIVISION.
       N-MAIN.
           DISPLAY "DONE".
           STOP RUN.
