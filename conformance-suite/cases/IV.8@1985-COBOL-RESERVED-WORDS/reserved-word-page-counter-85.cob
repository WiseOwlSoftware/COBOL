      *>--- conformance-case
      *> id: reserved-word-page-counter-85
      *> rules: [1985-SR-IV.8-T2]
      *> flag: {kind: syntax, at: [85]}
      *> control: reserved-word-page-counter-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.3 p1: "must not appear in the programs as
      *> user-defined words or system-names". PAGE-COUNTER, a special
      *> register, stands in the second table of §1985:IV.8. The marked
      *> line writes it as a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVPGC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  PAGE-COUNTER PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE NAME".
           STOP RUN.
