      *>--- conformance-case
      *> id: string-only-literal-is-national
      *> rules: [2002-SR-14.8.39.2-1, 2014-SR-14.9.39.2-1,
      *>    SR-14.9.43.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: string-only-literal-is-national-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR1 (§2014:14.9.39.2 SR1, §2002:14.8.39.2
      *> SR1): "If any one of literal-1, literal-2, identifier-1,
      *> identifier-2, or identifier-3 is of class national, then all
      *> shall be of class national."
      *> Literal-1 is the one operand of class national; identifier-3
      *> is of class alphanumeric. A compiler that looks for a
      *> national operand among the identifiers and the delimiters
      *> accepts the statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STOLIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC X(6) VALUE ALL "-".
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING N"AB" DELIMITED BY SIZE INTO R
           DISPLAY R
           STOP RUN.
