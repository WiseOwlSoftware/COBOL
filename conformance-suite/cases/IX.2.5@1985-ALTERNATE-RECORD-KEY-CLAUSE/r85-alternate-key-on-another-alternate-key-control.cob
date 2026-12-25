      *>--- conformance-case
      *> id: r85-alternate-key-on-another-alternate-key-control
      *> rules: [1985-SR-IX.2.5.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.5.3 SR4: "Data-name-1 must not reference an item
      *> whose leftmost character position corresponds to the leftmost
      *> character position of the prime record key or of any other
      *> alternate record key associated with this file." The program
      *> without the violation; the control of
      *> r85-alternate-key-on-another-alternate-key. The key F1-T lies
      *> inside the key F1-P and begins one position later, which the
      *> rule allows: a compiler that refuses each overlap of two keys
      *> fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CSC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CSC1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K
               ALTERNATE RECORD KEY IS F1-P
               ALTERNATE RECORD KEY IS F1-A
               ALTERNATE RECORD KEY IS F1-T.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(3).
           05  F1-A PIC X(4).
           05  F1-N PIC 9(4).
           05  F1-S REDEFINES F1-N PIC X(2).
           05  F1-P REDEFINES F1-N PIC X(4).
           05  F1-Q REDEFINES F1-N.
               10  FILLER PIC X.
               10  F1-T PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
