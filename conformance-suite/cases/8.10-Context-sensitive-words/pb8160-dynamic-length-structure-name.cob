      *>--- conformance-case
      *> id: pb8160-dynamic-length-structure-name
      *> rules: [SR-8.10-T3.22, 2014-SR-8.10-T1.69, 2014-GR-8.10-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - the dynamic-length-structure clause permits
      *> STRUCTURE after DYNAMIC LENGTH, so the word there is the
      *> keyword and the clause has no structure name.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160W.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE IS PREFIXED.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
