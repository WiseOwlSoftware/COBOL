      *>--- conformance-case
      *> id: pb7770_io_control_second_sentence_period
      *> rules: [FMT-12.4.6.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - a second period after the SAME clause's
      *> sentence. The 2023 format (§2023:12.4.6.2) prints two groups,
      *> "[ [ apply-commit-clause] . ] [ [ { same-clause }... ]. ]", and
      *> "The apply-commit and same clauses may be specified in any
      *> order", so the second period is the APPLY COMMIT group
      *> written with its clause omitted: accepted.
      *> The 1985, 2002 and 2014 formats (§1985:VII.2.10.2,
      *> §2002:12.3.5.1, §2014:12.4.5.1) print ONE period after the
      *> clauses, and the punctuation a format prints is binding
      *> (§1985:IV.4.2.1 rule 3, §2002:5.1, §2014:5.2): refused there
      *> at the second one (COBOL3407). The control accepted there is
      *> pb7770_io_control_lone_period, and every SAME case.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770SS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770SSF1.dat".
           SELECT F2 ASSIGN TO "PB7770SSF2.dat".
       I-O-CONTROL. SAME AREA FOR F1 F2. .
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
