      *>--- conformance-case
      *> id: record-contains-national-over
      *> rules: [GR-13.18.43.4-1, GR-13.18.43.4-3,
      *>    2014-GR-13.18.43.3-1, 2014-GR-13.18.43.3-3,
      *>    2002-GR-13.16.41.3-1, 2002-GR-13.16.41.3-3,
      *>    SR-13.18.43.3-3, 2014-SR-13.18.43.2-2,
      *>    2002-SR-13.16.41.2-2]
      *> flag: {kind: syntax, at: {from: 2002}, why: "a record
      *>     description larger than integer-1 breaks a syntax rule of
      *>     the clause (§2023:13.18.43.3 SR3)", conflict: "the RECORD
      *>     clause of F and the record description entry F-R"}
      *> control: record-contains-national-over-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.43.4 GR1: "Each integer in a RECORD clause
      *> specifies a record size in terms of bytes." GR3: the size is
      *> the number of bytes "regardless of the types of characters
      *> used to represent the items within the logical record". NB is
      *> the number of bytes of four national characters, whatever a
      *> national character has (the compiler gives it), so a record of
      *> five is larger, which §2023:13.18.43.3 SR3 forbids. Fails if
      *> the characters are counted: five are no more than NB where a
      *> national character has two bytes or more.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A16RNF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT A ASSIGN TO "A16RNFA.DAT".
           SELECT F ASSIGN TO "A16RNFF.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  A.
       01  A-4 PIC N(4).
       01  NB CONSTANT AS BYTE-LENGTH OF A-4.
<<     FD  F RECORD CONTAINS NB CHARACTERS.
<<     01  F-R PIC N(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
