      *>--- conformance-case
      *> id: pb7726-validate-status-of-wrong-class
      *> rules: [SR-13.18.62.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The VALIDATE-STATUS sender is a valid sending operand for a
      *> MOVE to the subject (§2002:13.16.60.2 SR1, §2014:13.18.62.2
      *> SR1, §2023:13.18.62.3 SR1). (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726CU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC A(2) VALUE "AB".
       01 SUBJ PIC 9(2).
       01 ST PIC 9(2) VALIDATE-STATUS IS WS-A
          WHEN ERROR FOR SUBJ.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE SUBJ.
           STOP RUN.
