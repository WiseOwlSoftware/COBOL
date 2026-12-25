      *>--- conformance-case
      *> id: words-near-the-debug-words-85
      *> rules: [1985-GR-XV.1.3.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:XV.1.3.2: "The reserved word DEBUG-ITEM is the name for a
      *> special register generated automatically by the implementor's
      *> code that supports the debugging facility."
      *> §1985:XV.1.3.2: "The names of the subordinate data items in
      *> DEBUG-ITEM are also reserved words."
      *> The control of the seven tests debug-word-...-85: words that
      *> differ from DEBUG-ITEM and from the names of its subordinate
      *> items in a character or two are user-defined words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGRSV0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DEBUGS-ITEM PIC X(2).
       01  DEBUG-LINES PIC X(2).
       01  DEBUG-NAMES PIC X(2).
       01  DEBUG-SUB-4 PIC X(2).
       01  DEBUG-SUB2 PIC X(2).
       01  DEBUG-SUB-33 PIC X(2).
       01  DEBUG-CONTENT PIC X(2).
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "NAMES".
           STOP RUN.
