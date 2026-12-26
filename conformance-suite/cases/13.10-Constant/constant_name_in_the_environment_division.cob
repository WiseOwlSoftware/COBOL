      *>--- conformance-case
      *> id: constant_name_in_the_environment_division
      *> rules: [2002-SR-13.9.2-2, 2014-SR-13.10.2-2, SR-13.10.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.10.3 SR2 (§2014:13.10.2 SR2, §2002:13.9.2 SR2):
      *> "constant-name-1 may be used anywhere that a format specifies
      *> a literal of the class and category of constant-name-1."
      *> The CLASS clause of the SPECIAL-NAMES paragraph specifies a
      *> literal, whose characters are those of the class. K-V stands
      *> there, before its constant entry in the data division, so the
      *> class VOWEL has the characters A and E: AE is of the class, AK
      *> is not.
      *> Fails if a constant-name is taken in the data and the
      *> procedure division only, or if the characters of the name are
      *> taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310KE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS VOWEL IS K-V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K-V CONSTANT AS "AE".
       01  W PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "AE" TO W.
           PERFORM SHOW-W.
           MOVE "AK" TO W.
           PERFORM SHOW-W.
           STOP RUN.
       SHOW-W.
           IF W IS VOWEL
               DISPLAY W " IS OF THE CLASS"
           ELSE
               DISPLAY W " IS NOT"
           END-IF.
