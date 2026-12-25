      *>--- conformance-case
      *> id: use-of-the-calling-program-not-for-the-called-85
      *> rules: [1985-GR-VII.4.6.4-1, 1985-GR-VIII.4.8.4-1,
      *>    1985-GR-IX.4.8.4-1, 1985-GR-XIII.4.8.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.6.4 GR1, and the same rule for relative, indexed
      *> and report files: "Only a declarative within the separately
      *> compiled program that contains the statement which caused the
      *> qualifying condition is invoked"; "If no qualifying declarative
      *> exists in the separately compiled program, no declarative is
      *> executed." M6UCLB is separately compiled and has no
      *> declaratives. No file of its name exists, so its OPEN INPUT is
      *> unsuccessful. The program that calls it has a USE procedure for
      *> the INPUT mode, which would qualify if it stood in M6UCLB. The
      *> statement after the OPEN is STOP RUN: whether the run unit ends
      *> at the critical status, which the implementor defines
      *> (§1985:VII.1.3.5), or goes on to the STOP RUN, no other line
      *> can come.
      *> Fails if the declaratives of the calling program serve the
      *> called one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6UCLA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON INPUT.
       D-1-P.
           DISPLAY "USE PROCEDURE OF THE CALLING PROGRAM".
       END DECLARATIVES.
       MAIN-1 SECTION.
       P-1.
           DISPLAY "BEFORE THE CALL STATEMENT".
           CALL "M6UCLB".
           STOP RUN.
       END PROGRAM M6UCLA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M6UCLB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m6uclb-absent.dat"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       P-1.
           OPEN INPUT F1.
           STOP RUN.
       END PROGRAM M6UCLB.
