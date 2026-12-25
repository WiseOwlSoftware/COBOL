      *>--- conformance-case
      *> id: r85-alternate-key-on-another-alternate-key
      *> rules: [1985-SR-IX.2.5.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-alternate-key-on-another-alternate-key-control
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR4: "Data-name-1 must not reference an item
      *> whose leftmost character position corresponds to the leftmost
      *> character position of the prime record key or of any other
      *> alternate record key associated with this file." The alternate
      *> key F1-S begins where the alternate key F1-P begins.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CSF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CSF1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K
               ALTERNATE RECORD KEY IS F1-P
<<             ALTERNATE RECORD KEY IS F1-S.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(3).
           05  F1-A PIC X(4).
           05  F1-N PIC 9(4).
           05  F1-S REDEFINES F1-N PIC X(2).
           05  F1-P REDEFINES F1-N PIC X(4).
       WORKING-STORAGE SECTION.
       01  W-K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
