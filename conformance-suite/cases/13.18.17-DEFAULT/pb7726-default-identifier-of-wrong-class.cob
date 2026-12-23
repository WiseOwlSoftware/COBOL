      *>--- conformance-case
      *> id: pb7726-default-identifier-of-wrong-class
      *> rules: [SR-13.18.17.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The DEFAULT data item is a valid sending operand for a MOVE to
      *> the subject (§2002:13.16.16.2 SR2, §2014:13.18.17.2 SR2,
      *> §2023:13.18.17.3 SR2). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(2) VALUE "AB".
       01 SUBJ PIC 9(2) DEFAULT WS-A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
