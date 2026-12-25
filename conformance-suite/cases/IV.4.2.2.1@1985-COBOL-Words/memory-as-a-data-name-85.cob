      *>--- conformance-case
      *> id: memory-as-a-data-name-85
      *> rules: [1985-SR-IV.4.2.2.1.3-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: zero-as-a-data-name-85-control
      *>---
      *> §1985:IV.4.2.2.1.3 p1: reserved words "must not appear in the
      *> programs as user-defined words or system-names". The marked
      *> line writes MEMORY as a data-name; it is a word of the MEMORY
      *> SIZE clause, which COBOL 2002 withdrew.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVMEMO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  MEMORY PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
