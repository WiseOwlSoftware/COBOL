      *>--- conformance-case
      *> id: pb7949_procedure_name_of_30_digits
      *> rules: [1985-SR-IV.4.2.2.1-p1, 2002-SR-8.3.1.1-p1,
      *>    2014-SR-8.3.1.1-p1, SR-8.3.2.1-p1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB7949 - 8.3.2.1: "A COBOL word is a character-string
      *> of not more than 63 characters that forms a compiler-directive
      *> word, a context-sensitive word, an intrinsic-function-name, a
      *> reserved word, a system-name, or a user-defined word".
      *> COBOL-2002 and 2014, 8.3.1.1: 31 characters. COBOL-85,
      *> IV.4.2.2.1: 30 characters. A paragraph-name and a section-name
      *> may hold no letter (8.3.2.2), and are words all the same.
      *> The control: a paragraph-name of 30 digits, the limit of
      *> COBOL-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7949A.
       PROCEDURE DIVISION.
       M SECTION.
       M-P.
           PERFORM
           123456789012345678901234567890.
           PERFORM 999999999999999999999999999999.
           STOP RUN.
       S SECTION.
       123456789012345678901234567890.
           DISPLAY "paragraph".
       999999999999999999999999999999 SECTION.
       T-P.
           DISPLAY "section".
