      *>--- conformance-case
      *> id: pb7770-io-control-period-beyond-the-format
      *> rules: [FMT-12.4.6.2, 2002-FMT-12.3.5.1, 2014-FMT-12.4.5.1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - three periods after the header and no clause:
      *> one more than the two groups of the 2023 format give
      *> (§2023:12.4.6.2), and two more than the one group of the 1985,
      *> 2002 and 2014 formats (§1985:VII.2.10.2, §2002:12.3.5.1,
      *> §2014:12.4.5.1). Refused at every edition (COBOL3407).
      *> Controls: pb7770_io_control_two_groups_2023 (G1, two periods)
      *> and pb7770_io_control_lone_period (one).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770P3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770P3F1.dat".
           SELECT F2 ASSIGN TO "PB7770P3F2.dat".
       I-O-CONTROL. . . .
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "OK".
           STOP RUN.
