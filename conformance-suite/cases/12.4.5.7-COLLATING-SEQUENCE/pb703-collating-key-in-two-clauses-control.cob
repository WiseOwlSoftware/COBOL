      *>--- conformance-case
      *> id: pb703-collating-key-in-two-clauses-control
      *> rules: [SR-12.4.5.7.3-8, 2014-SR-12.4.4.6.2-8,
      *>    2002-SR-12.3.4.6.2-7]
      *> accept: {from: 2002}
      *> requires: [A.3-41]
      *> source-format: fixed
      *>---
      *> The control of pb703-collating-key-in-two-clauses:
      *> the second clause names IX-ALT alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB703TWOK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET REV IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET DREV IS "9876543210".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IXF ASSIGN TO "PB703TWOK.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS DYNAMIC
               RECORD KEY IS IX-KEY
               ALTERNATE RECORD KEY IS IX-ALT
               COLLATING SEQUENCE OF IX-KEY IS REV
               COLLATING SEQUENCE OF IX-ALT IS DREV.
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
