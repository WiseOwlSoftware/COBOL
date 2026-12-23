      *>--- conformance-case
      *> id: pb7949_paragraph_name_of_64_digits
      *> rules: [SR-8.3.2.1-p1]
      *> flag: {kind: syntax, at: {from: 2023}, why: "the length of a
      *>     word is read in the text"}
      *> control: pb7949_procedure_name_of_63_digits
      *> source-format: fixed
      *>---
      *> kb/Work PB7949 - 8.3.2.1: "A COBOL word is a character-string
      *> of not more than 63 characters that forms a compiler-directive
      *> word, a context-sensitive word, an intrinsic-function-name, a
      *> reserved word, a system-name, or a user-defined word".
      *> COBOL-2002 and 2014, 8.3.1.1: 31 characters. COBOL-85,
      *> IV.4.2.2.1: 30 characters. A paragraph-name and a section-name
      *> may hold no letter (8.3.2.2), and are words all the same.
      *> A paragraph-name of 64 digits (its sequence number area reads
      *> <<).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7949CP.
       PROCEDURE DIVISION.
       M.
           GO TO E.
<<     1234567890123456789012345678901234567890123456789012345678901234.
           DISPLAY "digits".
       E.
           DISPLAY "end".
           STOP RUN.
