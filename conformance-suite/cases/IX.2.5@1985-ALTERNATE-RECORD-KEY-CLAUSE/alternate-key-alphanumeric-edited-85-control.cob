      *>--- conformance-case
      *> id: alternate-key-alphanumeric-edited-85-control
      *> rules: [1985-SR-IX.2.5.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of alternate-key-alphanumeric-edited-85: the key
      *> is F-A, of the category alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTEDITK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "altedit.dat"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F-K
               ALTERNATE RECORD KEY IS F-A.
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
