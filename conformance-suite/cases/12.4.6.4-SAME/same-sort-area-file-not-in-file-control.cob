      *>--- conformance-case
      *> id: same-sort-area-file-not-in-file-control
      *> rules: [SR-12.4.6.4.3-2, 2014-SR-12.4.6.2-2,
      *>    2002-SR-12.3.6.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same-sort-area-file-not-in-file-control-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:12.4.6.4.3 SR2 (§2014:12.4.6.2 SR2, §2002:12.3.6.2 SR2):
      *> "File-name-1 and file-name-2 shall be specified in the
      *> FILE-CONTROL paragraph of the source element that contains this
      *> SAME clause."
      *> NOPE, in a sort-merge-area format SAME clause, is not. S1 is a
      *> sort file, as the clause needs one. Fails if only the names of
      *> the other formats are looked up.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMSNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "samsnf1.dat".
           SELECT S1 ASSIGN TO "samsnfs.dat".
       I-O-CONTROL.
<<         SAME SORT AREA FOR S1 NOPE.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(6).
       SD S1.
       01 S1-REC PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
