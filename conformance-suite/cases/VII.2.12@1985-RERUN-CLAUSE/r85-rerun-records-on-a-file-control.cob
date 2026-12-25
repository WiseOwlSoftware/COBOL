      *>--- conformance-case
      *> id: r85-rerun-records-on-a-file-control
      *> rules: [1985-SR-VII.2.12.3-3]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> The control of r85-rerun-records-on-a-file: the ON phrase
      *> names an implementor-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16RRC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "A16RRC1.DAT".
           SELECT CKPT ASSIGN TO "A16RRC2.DAT".
       I-O-CONTROL.
           RERUN ON SYSCKPT EVERY 100 RECORDS OF F1.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  CKPT.
       01  CKPT-REC PIC X(80).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
