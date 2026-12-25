      *>--- conformance-case
      *> id: g2002-padding-item-national
      *> rules: [2002-SR-12.3.4.10.2-3]
      *> flag: {kind: syntax, at: [2002]}
      *> control: g2002-padding-item-numeric-control
      *> requires: [padding-character-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:12.3.4.10.2 SR3: "Data-name-1 shall be a one-character
      *> data item of category alphanumeric": PAD-CHAR has one
      *> character and is of category national. Fails if every item of
      *> one character that is not numeric is taken. The PADDING
      *> CHARACTER clause is obsolete at 2002, so the control marks its
      *> own.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28PDN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUT-FILE ASSIGN TO "m28pdn.dat"
               ORGANIZATION IS SEQUENTIAL
<<             PADDING CHARACTER IS PAD-CHAR.
       DATA DIVISION.
       FILE SECTION.
       FD  OUT-FILE.
       01  OUT-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  PAD-CHAR PIC N VALUE N"*".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
