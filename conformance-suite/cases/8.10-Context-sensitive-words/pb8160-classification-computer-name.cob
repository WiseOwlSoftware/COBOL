      *>--- conformance-case
      *> id: pb8160-classification-computer-name
      *> rules: [SR-8.10-T1.19, 2002-SR-8.10-T1.10,
      *>     2014-SR-8.10-T1.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the OBJECT-COMPUTER format permits
      *> CLASSIFICATION directly after the period, so the word there
      *> is the keyword of the CHARACTER CLASSIFICATION clause and no
      *> computer-name-1, and the clause is not complete.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. CLASSIFICATION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
