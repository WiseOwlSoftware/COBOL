      *>--- conformance-case
      *> id: externalized_names_named_by_their_words
      *> rules: [SR-8.3.2.2-p12, 2014-SR-8.3.1.1.1-p12,
      *>    2002-SR-8.3.1.1.1-p12]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.1.1, §2014:8.3.1.1.1 and §2023:8.3.2.2: "All other
      *> references to names for which externalization is permitted
      *> shall be specified using the user-defined words, as opposed to
      *> the externalized names."
      *> The class, the function and the external file each have an AS
      *> phrase, and the program names them by their words.
      *> The control of 2014-SR-8_3_1_1_1-p12, -p12-2 and -p12-3.
       IDENTIFICATION DIVISION.
       CLASS-ID. S12CD AS "LITC".
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SAY.
       PROCEDURE DIVISION.
           DISPLAY "SAID".
       END METHOD SAY.
       END FACTORY.
       END CLASS S12CD.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. S12FD AS "LITFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(3).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FUN" TO R.
       END FUNCTION S12FD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S12PD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12CD AS "LITC"
           FUNCTION S12FD AS "LITFN".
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
           INVOKE S12CD "SAY"
           MOVE FUNCTION S12FD TO W
           DISPLAY W
           OPEN OUTPUT XF
           CLOSE XF
           DISPLAY "OPENED"
           STOP RUN.
       END PROGRAM S12PD.
