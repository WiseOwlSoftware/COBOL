      *>--- conformance-case
      *> id: alternate-key-alphanumeric-edited-85
      *> rules: [1985-SR-IX.2.5.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: alternate-key-alphanumeric-edited-85-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR2: "Data-name-1 must be defined as a data
      *> item of the category alphanumeric within a record description
      *> entry associated with the file-name to which the ALTERNATE
      *> RECORD KEY clause is subordinate." F-E, PIC XXBX, is of the
      *> class alphanumeric and of the category alphanumeric edited.
      *> Fails if the class is looked at in place of the category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTEDIT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "altedit.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-K
<<             ALTERNATE RECORD KEY IS F-E.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-K PIC X(3).
           05  F-A PIC X(4).
           05  F-E PIC XXBX.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
