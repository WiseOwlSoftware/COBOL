      *>--- conformance-case
      *> id: pb8160_classification_free_position
      *> rules: [SR-8.10-T1.19, 2002-SR-8.10-T1.10,
      *>     2014-SR-8.10-T1.13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: CLASSIFICATION is
      *> alphabet-name-1 of the PROGRAM COLLATING SEQUENCE clause, a
      *> position where the format prints no such keyword. The
      *> alphabet puts B before A, so the comparison shows that it is
      *> the sequence in use.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS CLASSIFICATION.
       SPECIAL-NAMES.
           ALPHABET CLASSIFICATION IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X-A PIC X VALUE "A".
       01  X-B PIC X VALUE "B".
       PROCEDURE DIVISION.
       MAIN-P.
           IF X-B < X-A DISPLAY "B FIRST" ELSE DISPLAY "A FIRST".
           STOP RUN.
