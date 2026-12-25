      *>--- conformance-case
      *> id: file-collating-second-name-no-key
      *> rules: [SR-12.4.5.7.3-4, 2014-SR-12.4.4.6.2-4,
      *>    2002-SR-12.3.4.6.2-4]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: file-collating-second-name-no-key-control
      *> source-format: fixed
      *>---
      *> §2023:12.4.5.7.3 SR4 (§2014:12.4.4.6.2, §2002:12.3.4.6.2):
      *> "Data-name-1 shall be a name specified as the data-name in an
      *> ALTERNATE RECORD KEY clause or in a RECORD KEY clause in the
      *> file control entry." The OF phrase lists two names: IDX-KEY,
      *> the prime record key, and IDX-DATA, which is no key.
      *> Fails if only the first name of the list is checked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COLKEY2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IDX-FILE ASSIGN TO "COLKEY2.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IDX-KEY
<<             COLLATING SEQUENCE OF IDX-KEY IDX-DATA IS STD.
       DATA DIVISION.
       FILE SECTION.
       FD  IDX-FILE.
       01  IDX-REC.
           05  IDX-KEY  PIC X.
           05  IDX-DATA PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
