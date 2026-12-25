      *>--- conformance-case
      *> id: type-strong-first-record-of-a-file-redefined
      *> rules: [2002-SR-13.16.55.2-4, 2014-SR-13.18.57.2-4,
      *>    SR-13.18.57.3-4]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "F-TYPED, of
      *>    a strong type, and F-OTHER, which redefines it"}
      *> control: type-first-record-of-a-file-weak
      *> source-format: fixed
      *>---
      *> §2023:13.18.57.3 SR4: "If type-name-1 is described with the STRONG
      *> phrase, the subject of the entry shall not be implicitly or
      *> explicitly redefined in whole or in part."
      *> F-TYPED, of the strong type ST, is the first record of the file and
      *> F-OTHER, the second, redefines it implicitly. Fails if only a later
      *> record of a file is checked for a strong type.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYSTRFST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "TYSTRFST.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
<<     01  F-TYPED TYPE ST.
<<     01  F-OTHER PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST TYPEDEF STRONG.
           05  ST-A PIC X(2).
           05  ST-B PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
