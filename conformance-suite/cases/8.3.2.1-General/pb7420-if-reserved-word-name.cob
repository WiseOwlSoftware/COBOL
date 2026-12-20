      *>--- conformance-case
      *> id: pb7420-if-reserved-word-name
      *> rules: [SR-8.3.2.1-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7420 - the compilation-variable-name of a defined
      *> condition (7.3.8.2) is a user-defined word (8.3.2.2.3), which no
      *> reserved word may be (8.3.2.1 SR1). >>IF ADD IS DEFINED writes the
      *> reserved word ADD where the name stands, and is refused naming the
      *> word (COBOL0901), not as a malformed expression.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7420IF.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
       >>IF ADD IS DEFINED
           DISPLAY "DEFINED"
       >>END-IF
           STOP RUN.
