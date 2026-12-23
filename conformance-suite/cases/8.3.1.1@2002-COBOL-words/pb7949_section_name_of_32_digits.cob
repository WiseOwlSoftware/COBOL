      *>--- conformance-case
      *> id: pb7949_section_name_of_32_digits
      *> rules: [2002-SR-8.3.1.1-p1, 2014-SR-8.3.1.1-p1]
      *> flag: {kind: syntax, at: [2002, 2014], why: "the length of a
      *>     word is read in the text"}
      *> control: pb7949_procedure_name_of_31_digits
      *> source-format: fixed
      *>---
      *> kb/Work PB7949 - 8.3.2.1: "A COBOL word is a character-string
      *> of not more than 63 characters that forms a compiler-directive
      *> word, a context-sensitive word, an intrinsic-function-name, a
      *> reserved word, a system-name, or a user-defined word".
      *> COBOL-2002 and 2014, 8.3.1.1: 31 characters. COBOL-85,
      *> IV.4.2.2.1: 30 characters. A paragraph-name and a section-name
      *> may hold no letter (8.3.2.2), and are words all the same.
      *> A section-name of 32 digits (its sequence number area reads
      *> <<).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7949BS.
       PROCEDURE DIVISION.
       M SECTION.
       M-P.
           GO TO E-S.
<<     12345678901234567890123456789012 SECTION.
       D-P.
           DISPLAY "digits".
       E-S SECTION.
       E-P.
           DISPLAY "end".
           STOP RUN.
