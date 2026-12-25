      *>--- conformance-case
      *> id: reserved-word-page-counter-85-control
      *> rules: [1985-SR-IV.8-T2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of reserved-word-page-counter-85: PAGE-COUNTER-X is
      *> no reserved word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RSVPGCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PAGE-COUNTER-X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ONE NAME".
           STOP RUN.
