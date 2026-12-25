      *>--- conformance-case
      *> id: 2014-SR-8_3_1_1_1-p12-3
      *> rules: [SR-8.3.2.2-p12, 2014-SR-8.3.1.1.1-p12,
      *>    2002-SR-8.3.1.1.1-p12]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: externalized_names_named_by_their_words
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "All other
      *> references to names for which externalization is permitted
      *> shall be specified using the user-defined words, as opposed to
      *> the externalized names."
      *> The marked OPEN names the file by its externalized name.
      *> Fails if a file is found by the literal of its AS phrase.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12CC AS "LITC".
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "SAID".
       END METHOD SAY.
       END FACTORY.
       END CLASS S12CC.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S12FC AS "LITFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION S12FC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12PC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12CC AS "LITC"
           FUNCTION S12FC AS "LITFN".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "extuse.dat".
       DATA DIVISION.
       FILE SECTION.
       FD XF IS EXTERNAL AS "LITF".
       01 XR PIC X(3).
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       M-P.
           INVOKE S12CC "SAY"
           MOVE FUNCTION S12FC TO W
           DISPLAY W
<<         OPEN OUTPUT LITF
           CLOSE XF
           DISPLAY "OPENED"
           STOP RUN.
       END PROGRAM S12PC.
