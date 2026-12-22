      *>--- conformance-case
      *> id: pb7726-sign-condition-on-an-address
      *> rules: [2002-FMT-8.8.4.1.6.1, SR-8.8.4.7.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7726_conforming_twins
      *> source-format: fixed
      *>---
      *> The sign condition is written on an arithmetic expression
      *> (§2002:8.8.4.1.6.1; §2014:8.8.4.1.6.2 SR1 and §2023:8.8.4.7.3
      *> SR1 say which). A data-address-identifier is a data item of
      *> class pointer (§2002:8.4.2.11.3 GR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF ADDRESS OF A IS POSITIVE
               DISPLAY "END"
           END-IF.
           STOP RUN.
