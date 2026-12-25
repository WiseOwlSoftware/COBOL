      *>--- conformance-case
      *> id: use-file-and-exception-once-refusal-control
      *> rules: [SR-14.9.49.3-8, 2014-SR-14.9.45.2-8,
      *>     2002-SR-14.8.45.2-8, SR-14.9.49.3-13, 2014-SR-14.9.45.2-13,
      *>     2002-SR-14.8.45.2-13, SR-14.9.49.3-14,
      *>     2014-SR-14.9.45.2-14, 2002-SR-14.8.45.2-14]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The legal twin of the refused forms of ISO 14.9.49.3 SR8, SR13
      *> and SR14: each file is named by one USE, each pair of
      *> exception-name and file-name is written once, and each
      *> exception-name of a FILE phrase begins with EC-I-O.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UFEOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "C4UFEOKF1.dat".
           SELECT F2 ASSIGN TO "C4UFEOKF2.dat".
           SELECT F3 ASSIGN TO "C4UFEOKF3.dat".
           SELECT F4 ASSIGN TO "C4UFEOKF4.dat".
           SELECT F5 ASSIGN TO "C4UFEOKF5.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-R PIC X(4).
       FD F2.
       01 F2-R PIC X(4).
       FD F3.
       01 F3-R PIC X(4).
       FD F4.
       01 F4-R PIC X(4).
       FD F5.
       01 F5-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       E1P.
           CONTINUE.
       E2 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F2.
       E2P.
           CONTINUE.
       E3 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F3.
       E3P.
           CONTINUE.
       E4 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O-AT-END FILE F4.
       E4P.
           CONTINUE.
       E5 SECTION. USE AFTER EXCEPTION CONDITION EC-I-O-EOP FILE F5.
       E5P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
