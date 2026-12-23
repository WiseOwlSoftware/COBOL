      *>--- conformance-case
      *> id: pb7726-procedure-name-of-no-method-paragraph
      *> rules: [SR-14.9.28.3-12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> A procedure-name is referred to in the source element that
      *> declares it (§2002:8.4.5, §2014:8.4.5, §2023:8.4.6.1), and a
      *> method is its own source element. (kb/Work PB7726)
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7726CR.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
           PERFORM NOSUCH.
       END METHOD M1.
       END FACTORY.
       END CLASS PB7726CR.
