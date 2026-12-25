      *>--- conformance-case
      *> id: copy-without-its-period
      *> rules: [FMT-7.2.3.2, 2014-FMT-7.2.2.1, 2002-FMT-7.1.2.1,
      *>    1985-SR-XII.2.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: copy-without-its-period-control
      *> files: [M28CPY.cpy]
      *> source-format: fixed
      *>---
      *> §2023:7.2.3.2 (§2014:7.2.2.1, §2002:7.1.2.1): the general
      *> format of the COPY statement ends with a period. §1985:XII.2.3
      *> SR2: "The COPY statement must be preceded by a space and
      *> terminated by the separator period." No separator period
      *> follows the text-name; the period of the line ends the DISPLAY
      *> statement. Fails if the statement is taken to end at the first
      *> word that is no operand of it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M28CNP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(6) VALUE "BEFORE".
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY M28CPY DISPLAY W.
           STOP RUN.
