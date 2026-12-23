      *>--- conformance-case
      *> id: pb8160-classification-second-alphabet
      *> rules: [SR-8.10-T1.19, 2002-SR-8.10-T1.10,
      *>     2014-SR-8.10-T1.13]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8160 - after alphabet-name-1 of the PROGRAM
      *> COLLATING SEQUENCE clause the OBJECT-COMPUTER format permits
      *> the CHARACTER CLASSIFICATION clause as well as
      *> alphabet-name-2, so CLASSIFICATION there is the keyword and
      *> not the alphabet of that name.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. PC-1
           PROGRAM COLLATING SEQUENCE IS AL-1 CLASSIFICATION.
       SPECIAL-NAMES.
           ALPHABET AL-1 IS NATIVE
           ALPHABET CLASSIFICATION FOR NATIONAL IS NATIVE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RAN"
           STOP RUN.
