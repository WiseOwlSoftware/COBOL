      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2-copy-literal-1-concatenation-refused
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [G2CPS4.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 - "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, literal-2,
      *> literal-3, or literal-4": a concatenation expression as literal-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS405.
       PROCEDURE DIVISION.
       P1.
           COPY "G2CP" & "S4".
           STOP RUN.
      *>--- test
      *> id: g2-copy-literal-2-figurative-refused
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [G2CPS4.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 - "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, literal-2,
      *> literal-3, or literal-4": the figurative constant ALL "L" as literal-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS406.
       PROCEDURE DIVISION.
       P1.
           COPY G2CPS4 OF ALL "L".
           STOP RUN.
      *>--- test
      *> id: g2-copy-literal-3-concatenation-refused
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [G2CPS4.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 - "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, literal-2,
      *> literal-3, or literal-4": a concatenation expression as literal-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS407.
       PROCEDURE DIVISION.
       P1.
           COPY G2CPS4 REPLACING "A" & "B" BY "C".
           STOP RUN.
      *>--- test
      *> id: g2-copy-literal-3-figurative-refused
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [G2CPS4.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 - "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, literal-2,
      *> literal-3, or literal-4": the figurative constant ALL "W" as literal-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS403.
       PROCEDURE DIVISION.
       P1.
           COPY G2CPS4 REPLACING ALL "W" BY "C".
           STOP RUN.
      *>--- test
      *> id: g2-copy-literal-4-concatenation-refused
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [G2CPS4.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 - "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, literal-2,
      *> literal-3, or literal-4": a concatenation expression as literal-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS402.
       PROCEDURE DIVISION.
       P1.
           COPY G2CPS4 REPLACING "W" BY "C" & "D".
           STOP RUN.
      *>--- test
      *> id: g2-copy-literal-4-figurative-refused
      *> rules: [2002-SR-7.1.2.2-4]
      *> files: [G2CPS4.cpy]
      *> portable: unverified
      *>---
      *> §2002:7.1.2.2 SR4 - "A concatenation expression or figurative
      *> constant shall not be specified for literal-1, literal-2,
      *> literal-3, or literal-4": the figurative constant ALL "C" as literal-4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2CS404.
       PROCEDURE DIVISION.
       P1.
           COPY G2CPS4 REPLACING "W" BY ALL "C".
           STOP RUN.
