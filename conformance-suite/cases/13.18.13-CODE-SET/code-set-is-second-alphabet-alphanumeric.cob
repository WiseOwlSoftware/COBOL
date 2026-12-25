      *>--- conformance-case
      *> id: code-set-is-second-alphabet-alphanumeric
      *> rules: [SR-13.18.13.3-2, 2014-SR-13.18.13.2-2,
      *>    2002-SR-13.16.13.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: code-set-is-second-alphabet-alphanumeric-control
      *> constructs: [select-when-clause-2002]
      *> requires: [A.3-27, A.4.8]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.3 SR2: "Alphabet-name-2 shall reference an
      *> alphabet that defines a national coded character set."
      *> §2002:13.16.13.2 SR2 and §2014:13.18.13.2 SR2 say the same.
      *> The clause has the form without FOR and two names; the second
      *> is alphabet-name-2, and it is of an alphanumeric alphabet. The
      *> record description entries have SELECT WHEN clauses, so that
      *> both names are allowed (SR3). A compiler that asks for the
      *> class of the second alphabet in the phrase FOR NATIONAL only
      *> accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSPLN2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-ONE IS STANDARD-1
           ALPHABET A-TWO IS NATIVE
           ALPHABET A-NAT FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "cspln2.dat" ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F CODE-SET IS A-ONE A-TWO.
       01  R-A SELECT WHEN IS-A.
           05  K-A PIC X.
               88  IS-A VALUE "A".
           05  T-A PIC X(4).
       01  R-B SELECT WHEN OTHER.
           05  K-B PIC X.
           05  T-B PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
