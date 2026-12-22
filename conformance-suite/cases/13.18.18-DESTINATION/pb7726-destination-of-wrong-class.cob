      *>--- conformance-case
      *> id: pb7726-destination-of-wrong-class
      *> rules: [SR-13.18.18.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The DESTINATION data item is a valid receiving operand for a
      *> MOVE from the subject (§2002:13.16.17.2 SR1, §2014:13.18.18.2
      *> SR1, §2023:13.18.18.3 SR1). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(2).
       01 SUBJ PIC 9(2) DESTINATION WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE SUBJ.
           STOP RUN.
