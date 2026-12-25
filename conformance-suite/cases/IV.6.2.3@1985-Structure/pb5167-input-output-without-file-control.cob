      *>--- conformance-case
      *> id: pb5167-input-output-without-file-control
      *> rules: [1985-FMT-IV.6.2.3.1]
      *> flag: {kind: syntax, at: [85]}
      *> control: pb5167-input-output-without-file-control-control
      *> source-format: fixed
      *>---
      * X3.23-1985 IV 6.2.3.1 prints the INPUT-OUTPUT SECTION as
      * "INPUT-OUTPUT SECTION. FILE-CONTROL. {file-control-entry} ...
      * [ I-O-CONTROL. ... ]": FILE-CONTROL is not bracketed. The
      * section below writes I-O-CONTROL alone: the marked
      * section lacks its FILE-CONTROL paragraph. Fails if the
      * paragraph is optional, as it is from 2002 (kb/Work PB5167).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5167S.
       ENVIRONMENT DIVISION.
<<     INPUT-OUTPUT SECTION.
       I-O-CONTROL.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO FILE-CONTROL".
           STOP RUN.
