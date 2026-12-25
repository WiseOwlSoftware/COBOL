      *>--- conformance-case
      *> id: cd-initial-using-refusal-control
      *> rules: [2002-SR-A.1.2.2-2, 1985-SR-XIV.2.2.3-2, 1985-FMT-IV.6.3.2.2.1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of INITIAL in a CD entry of a program with
      *> USING (§2002:A.1.2.2 SR2): the entry does not specify INITIAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "C4CDUS" USING W.
           DISPLAY "OK".
           STOP RUN.
       END PROGRAM C4CDU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDUS.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X.
       COMMUNICATION SECTION.
<<     CD CIN FOR INPUT.
       01 R1 PIC X(87).
<<     PROCEDURE DIVISION USING P.
       S1.
           EXIT PROGRAM.
       END PROGRAM C4CDUS.
