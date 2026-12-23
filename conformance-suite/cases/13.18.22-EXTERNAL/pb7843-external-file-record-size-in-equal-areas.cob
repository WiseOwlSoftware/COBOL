      *>--- conformance-case
      *> id: pb7843-external-file-record-size-in-equal-areas
      *> rules: [GR-13.18.22.4-6, 2014-GR-13.18.22.3-4, 2002-GR-13.16.20.3-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.22.4 GR4 b) (2014 13.18.22.3 GR2 b), 2002 13.16.20.3 GR2 b)): "the data contained in all
      *> record description entries subordinate to that file description entry is external", and GR5 (2014, 2002 GR3): "If
      *> literal-1 is not specified, the externalized name of the file connector or record is the name specified in the
      *> file description entry or the data-name format of the entry-name clause, respectively." Each record of the file is
      *> an external record of its own name, and GR6 (2014, 2002 GR4) compares the descriptions of one record: "the records
      *> shall define the same number of bytes".
      *> R1 is 10 bytes here and 20 there, and R2 the other way about, so the two areas and the smallest and largest record
      *> sizes are equal and the two descriptions of each record are not. WiseOwl refuses both records of the second
      *> element (COBOL7735) at 2002 and 2014; at 2023 the rule is the run time's, EC-EXTERNAL-FORMAT-CONFLICT
      *> (pb7843_external_file_record_format_conflict).
      *> Why it can fail: the areas compared, which are 20 bytes each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843D.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1 PIC X(10).
       01  R2 PIC X(20).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7843E".
           STOP RUN.
       END PROGRAM PB7843D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843E.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  R1 PIC X(20).
       01  R2 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7843E.
