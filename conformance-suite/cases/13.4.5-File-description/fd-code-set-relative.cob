      *>--- conformance-case
      *> id: fd-code-set-relative
      *> rules: [SR-13.4.5.3-5, 2014-SR-13.4.4.2-4,
      *>    2002-SR-13.3.4.2-4, 1985-SR-X.4.2.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: fd-code-set-relative-control
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §2023:13.4.5.3 SR5 (§2014:13.4.4.2 SR4, §2002:13.3.4.2 SR4;
      *> §1985:X.4.2.3 SR2):
      *> "Format 1 is the file description entry for a sequential
      *> file." Formats 1 and 3 have the CODE-SET clause; format 2,
      *> that of a relative or an indexed file, has none. F is a
      *> relative file.
      *> Fails if only the LINAGE clause is held to the organization.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M420FCR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-SET IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m420fcr.dat"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F CODE-SET IS A-SET.
       01  F-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CONTROL".
           STOP RUN.
