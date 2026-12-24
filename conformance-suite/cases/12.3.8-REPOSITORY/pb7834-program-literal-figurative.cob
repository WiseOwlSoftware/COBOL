      *>--- conformance-case
      *> id: pb7834-program-literal-figurative
      *> rules: [SR-12.3.8.3-2, 2002-SR-12.2.7.2-2]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7834-program-literal-figurative-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7834. §2023:12.3.8.3 SR2 (§2014:12.3.7.2): the
      *> literals "shall be neither figurative constants nor
      *> zero-length literals"; §2002:12.2.7.2 SR2: they "shall not be
      *> figurative constants". SPACE is a figurative constant.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7834M1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
<<         PROGRAM PB7834P1 AS SPACE.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7834M1.
