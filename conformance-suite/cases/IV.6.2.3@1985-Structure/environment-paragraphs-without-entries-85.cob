      *>--- conformance-case
      *> id: environment-paragraphs-without-entries-85
      *> rules: [1985-FMT-IV.6.2.3.1, 1985-FMT-VII.2.10.2, 1985-FMT-XIII.2.4.2, 1985-FMT-VI.4.5.2,
      *>    1985-FMT-VIII.2.6.2, 1985-FMT-IX.2.8.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.2.3.1: the entry of the SPECIAL-NAMES paragraph and
      *> that of the I-O-CONTROL paragraph stand in brackets, so each
      *> paragraph header may be written alone. A compiler that asks
      *> for an entry refuses the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENVEMPTY.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "ENVEMPTY.TMP".
       I-O-CONTROL.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
