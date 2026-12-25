      *>--- conformance-case
      *> id: locale_words_in_and_outside_their_contexts
      *> rules: [2002-SR-8.10-T1.25, 2002-SR-8.10-T1.26,
      *>    2002-SR-8.10-T1.27, 2002-SR-8.10-T1.28, 2002-SR-8.10-T1.29,
      *>    2002-SR-8.10-T1.30, 2002-SR-8.10-T1.31, 2002-SR-8.10-T1.10,
      *>    2014-SR-8.10-T1.34, 2014-SR-8.10-T1.35, 2014-SR-8.10-T1.36,
      *>    2014-SR-8.10-T1.37, 2014-SR-8.10-T1.38, 2014-SR-8.10-T1.39,
      *>    2014-SR-8.10-T1.40, 2014-SR-8.10-T1.13, SR-8.10-T2.15,
      *>    SR-8.10-T2.16, SR-8.10-T2.17, SR-8.10-T2.18, SR-8.10-T2.19,
      *>    SR-8.10-T2.20, SR-8.10-T2.21, SR-8.10-T1.19]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:8.10 (§2002:8.10, §2014:8.10): "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
      *> The names of the categories are keywords in the SET statement,
      *> and CLASSIFICATION is one in the OBJECT-COMPUTER paragraph. In
      *> the DISPLAY statements, whose format permits none of them,
      *> they are the names of data items.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C8LCW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           CHARACTER CLASSIFICATION IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LC_ALL PIC X(6) VALUE "LC_ALL".
       01  LC_COLLATE PIC X(10) VALUE "LC_COLLATE".
       01  LC_CTYPE PIC X(8) VALUE "LC_CTYPE".
       01  LC_MESSAGES PIC X(11) VALUE "LC_MESSAGES".
       01  LC_MONETARY PIC X(11) VALUE "LC_MONETARY".
       01  LC_NUMERIC PIC X(10) VALUE "LC_NUMERIC".
       01  LC_TIME PIC X(7) VALUE "LC_TIME".
       01  CLASSIFICATION PIC X(14) VALUE "CLASSIFICATION".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY CLASSIFICATION
           SET LOCALE LC_ALL TO USER-DEFAULT
           DISPLAY LC_ALL
           SET LOCALE LC_COLLATE TO USER-DEFAULT
           DISPLAY LC_COLLATE
           SET LOCALE LC_CTYPE TO USER-DEFAULT
           DISPLAY LC_CTYPE
           SET LOCALE LC_MESSAGES TO USER-DEFAULT
           DISPLAY LC_MESSAGES
           SET LOCALE LC_MONETARY TO USER-DEFAULT
           DISPLAY LC_MONETARY
           SET LOCALE LC_NUMERIC TO USER-DEFAULT
           DISPLAY LC_NUMERIC
           SET LOCALE LC_TIME TO USER-DEFAULT
           DISPLAY LC_TIME
           STOP RUN.
