      *>--- conformance-case
      *> id: pb5577-class-numeric-subject
      *> rules: [2002-SR-13.16.11.2-1, 2014-SR-13.18.11.2-1,
      *>    SR-13.18.11.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb5577-class-numeric-subject-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.11.3 SR1 (ISO/IEC 1989:2002 §13.16.11.2 SR1):
      *> "The subject of the entry shall be of class alphabetic,
      *> alphanumeric, or national." A CLASS clause on a numeric item is
      *> refused by name, COBOL9446 (kb/Work PB5577 stage S3), whether or
      *> not a VALIDATE statement reaches the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577CN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NUM-REC.
<<        05 NUM      PIC 9(4) CLASS IS NUMERIC.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
