      *>--- conformance-case
      *> id: pb703-collating-key-in-two-clauses
      *> rules: [SR-12.4.5.7.3-8, 2014-SR-12.4.4.6.2-8,
      *>    2002-SR-12.3.4.6.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb703-collating-key-in-two-clauses-control
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.3 SR8 (§2014:12.4.4.6.2 SR8, §2002:12.3.4.6.2
      *> SR7): "Neither data-name-1 nor record-key-name-1 shall be
      *> specified in more than one COLLATING SEQUENCE clause." The first
      *> clause names IX-KEY; the marked one names it again, as the
      *> second name of its list. A name written twice in one clause
      *> is another matter (pb703_collating_key_named_twice).
      *> Fails if only the first name of each clause is compared.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB703TWO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET DREV IS "9876543210".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB703TWO.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               COLLATING SEQUENCE OF IX-KEY IS REV
<<             COLLATING SEQUENCE OF IX-ALT IX-KEY IS DREV.
       DATA DIVISION.
       FILE SECTION.
       FD  IXF.
       01  IX-REC.
           05  IX-KEY  PIC X.
           05  IX-ALT  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
