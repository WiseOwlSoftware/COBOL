      *>--- conformance-case
      *> id: pb7770-io-control-clauses-share-a-sentence
      *> rules: [FMT-12.4.6.2]
      *> constructs: [apply-commit-clause-2023]
      *> requires: [A.4.3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7770 - the APPLY COMMIT clause and a SAME clause in
      *> one sentence. §2023:12.4.6.2 prints a period inside each
      *> clause's own group, "[ [ apply-commit-clause] . ] [ [ {
      *> same-clause }... ]. ]", and §2023:5.2.1 binds the punctuation a
      *> format prints, so the first clause's period is missing:
      *> refused at 2023 (COBOL3408). Control:
      *> pb7770_io_control_two_groups_2023 (G5, the period written).
      *> Why it can fail: the two clauses read as one sentence, which
      *> compiled with no diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7770OS.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7770OSF1.dat".
           SELECT F2 ASSIGN TO "PB7770OSF2.dat".
           SELECT F3 ASSIGN TO "PB7770OSF3.dat".
       I-O-CONTROL. APPLY COMMIT ON F3
                     SAME AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R-F1 PIC X.
       FD F2.
       01 R-F2 PIC X.
       FD F3.
       01 R-F3 PIC X.
       PROCEDURE DIVISION.
       P.
           DISPLAY "OK".
           STOP RUN.
