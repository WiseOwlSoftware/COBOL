      *>--- conformance-case
      *> id: use-open-mode-once-refusal-control
      *> rules: [SR-14.9.49.3-7, 2014-SR-14.9.45.2-7,
      *>     2002-SR-14.8.45.2-7, 1985-SR-VII.4.6.3-6,
      *>     1985-SR-VIII.4.8.3-6, 1985-SR-IX.4.8.3-6,
      *>     1985-SR-XIII.4.8.3-6]
      *> accept: {from: 85}
      *> requires: [A.3-36]
      *> source-format: fixed
      *>---
      *> The legal twin of an open mode phrase specified twice (ISO
      *> 14.9.49.3 SR7): INPUT, OUTPUT, I-O and EXTEND are each
      *> specified once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4UOMOK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F2 ASSIGN TO "C4UOMOKF2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F2.
       01 F2-R PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       E1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       E1P.
           CONTINUE.
       E2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON OUTPUT.
       E2P.
           CONTINUE.
       E3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON I-O.
       E3P.
           CONTINUE.
       E4 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON EXTEND.
       E4P.
           CONTINUE.
       E5 SECTION. USE AFTER STANDARD ERROR PROCEDURE ON F2.
       E5P.
           CONTINUE.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "OK".
           STOP RUN.
