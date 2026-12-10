      *>--- conformance-case
      *> id: pb6993_record_depending_subscripted_85
      *> rules: [SR-13.18.43.3-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6993 - at COBOL-85 the RECORD clause's DEPENDING ON
      *> data-name-1 takes no subscript: a data-name in a general format
      *> "represents a word which must not be reference-modified,
      *> subscripted, or qualified unless specifically permitted by the
      *> rules of the format".
      *>   cite.py: OK  §1985:III.2 p69
      *> COBOL-2002 admits it (pb6993_record_depending_subscripted); the
      *> refusal at 85 is COBOL2024.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6993N3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT V-F ASSIGN TO "P6993N3.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD V-F RECORD IS VARYING IN SIZE FROM 1 TO 9
              DEPENDING ON R-LEN (2).
       01 V-R PIC X(9).
       WORKING-STORAGE SECTION.
       01 LENS.
          05 R-LEN PIC 9(2) OCCURS 2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
