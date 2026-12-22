      *>--- conformance-case
      *> id: local_file_name_not_visible_to_contained
      *> rules: [GR-13.4.5.1-p2]
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:13.4.5.1 p2 (GR-13.4.5.1-p2): "The file
      *> description entry furnishes information concerning the physical
      *> structure, identification, and the internal or external
      *> attributes of a file connector, of the associated records, and
      *> of the associated data items."
      *> The one violation is OPEN OUTPUT F1 in the contained program:
      *> F1 has no GLOBAL clause, so it is a local name of the
      *> containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "LOCALF.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(4).
       PROCEDURE DIVISION.
           CALL "INNERL"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERL.
       PROCEDURE DIVISION.
      *> refused: F1 is a local name of the containing program
           OPEN OUTPUT F1
           GOBACK.
       END PROGRAM INNERL.
       END PROGRAM OUTERL.
