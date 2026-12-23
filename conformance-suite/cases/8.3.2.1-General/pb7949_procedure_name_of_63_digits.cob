      *>--- conformance-case
      *> id: pb7949_procedure_name_of_63_digits
      *> rules: [SR-8.3.2.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> kb/Work PB7949 - 8.3.2.1: "A COBOL word is a character-string
      *> of not more than 63 characters that forms a compiler-directive
      *> word, a context-sensitive word, an intrinsic-function-name, a
      *> reserved word, a system-name, or a user-defined word".
      *> COBOL-2002 and 2014, 8.3.1.1: 31 characters. COBOL-85,
      *> IV.4.2.2.1: 30 characters. A paragraph-name and a section-name
      *> may hold no letter (8.3.2.2), and are words all the same.
      *> The control: a paragraph-name of 63 digits, the limit of
      *> COBOL-2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7949C.
       PROCEDURE DIVISION.
       M-P.
           PERFORM
       123456789012345678901234567890123456789012345678901234567890123.
           STOP RUN.
       123456789012345678901234567890123456789012345678901234567890123.
           DISPLAY "paragraph".
