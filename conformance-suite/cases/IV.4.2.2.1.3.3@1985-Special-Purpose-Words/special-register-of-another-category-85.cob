      *>--- conformance-case
      *> id: special-register-of-another-category-85
      *> rules: [1985-SR-IV.4.2.2.1.3.3.1-p1]
      *> flag: {kind: syntax, at: [85]}
      *> control: special-register-of-another-category-85-control
      *> requires: [A.3-37]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.3.3.1 p1: a special register may be used
      *> wherever an identifier is specified "provided that the special
      *> register is the same category as the data-name or identifier."
      *> §1985:VI.6.27.3 SR2: "Identifier-1, identifier-2,
      *> identifier-3, and identifier-5 must reference data items
      *> described, implicitly or explicitly, as category
      *> alphanumeric." LINAGE-COUNTER is an unsigned integer
      *> (§1985:VII.1.3.7), and in the marked line it is identifier-1.
      *> Fails if a register is accepted wherever an identifier may
      *> stand, without the check of its category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REGCAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P ASSIGN TO "REGCAT.PRT".
       DATA DIVISION.
       FILE SECTION.
       FD  P
           LINAGE IS 20 LINES.
       01  P-R PIC X(4).
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "2122".
       01  A PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P.
<<         UNSTRING LINAGE-COUNTER DELIMITED BY "1" INTO A.
           CLOSE P.
           DISPLAY "[" A "]".
           STOP RUN.
