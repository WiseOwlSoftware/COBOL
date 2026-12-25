      *>--- conformance-case
      *> id: linage-counter-as-a-data-name-85
      *> rules: [1985-SR-IV.4.2.2.1.3-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: zero-as-a-data-name-85-control
      *>---
      *> §1985:IV.4.2.2.1.3 p1: reserved words "must not appear in the
      *> programs as user-defined words or system-names". The marked
      *> line writes LINAGE-COUNTER as a data-name; it is a special
      *> register.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVLINA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  LINAGE-COUNTER PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
