      *>--- conformance-case
      *> id: pb1180-string-all-figurative-sender
      *> rules: [SR-14.9.43.3-2, 2014-SR-14.9.39.2-2,
      *>    2002-SR-14.8.39.2-2, 1985-SR-VI.6.25.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb1180-string-all-figurative-sender-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.43.3 SR2 (§2014:14.9.39.2 SR2, §2002:14.8.39.2 SR2;
      *> §1985:VI.6.25.3 SR1 says it with other words): "Literal-1 or
      *> literal-2 shall not be a figurative constant that begins with
      *> the word ALL." ALL ZEROES begins with it as ALL "0" does. Fails
      *> if only ALL with a literal is refused, or the word ALL is
      *> dropped before ZEROES. (kb/Work PB1180)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1180NALL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OUT1 PIC X(10) VALUE ".........".
       PROCEDURE DIVISION.
       MAIN-P.
<<         STRING ALL ZEROES DELIMITED BY SIZE INTO OUT1
           DISPLAY OUT1
           STOP RUN.
