*>--- conformance-case
*> id: pb7724-set-address-of-program-receiver
*> rules: [SR-14.9.39.3-21]
*> source-format: free
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724SA.
      *> 14.9.39.3 SR21 (2002 14.8.35.2 SR20, 2014 14.9.35.2 SR21): "Identifier-7 shall
      *> reference a data item of category program-pointer."  W is alphanumeric.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           SET W TO ADDRESS OF PROGRAM "PB7724SA".
           STOP RUN.
