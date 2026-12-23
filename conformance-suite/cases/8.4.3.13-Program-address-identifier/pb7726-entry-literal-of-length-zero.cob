      *>--- conformance-case
      *> id: pb7726-entry-literal-of-length-zero
      *> rules: [2002-SR-8.4.2.12.2-2, SR-8.4.3.13.3-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> SET ... TO ENTRY is an extension; its literal follows the rule
      *> of the program-address-identifier. §2002:8.4.2.12.2 SR2:
      *> "Literal-1 shall be an alphanumeric or national literal";
      *> §2014:8.4.2.13.2 SR2 and §2023:8.4.3.13.3 SR2 add "whose
      *> length is not zero".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7726F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET P TO ENTRY "".
           STOP RUN.
