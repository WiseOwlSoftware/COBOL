      *>--- conformance-case
      *> id: pb370_use_file_beats_mode-use-85
      *> rules: [1985-GR-VIII.4.8.4-5, 1985-GR-VII.4.6.4-4, 1985-GR-VIII.4.8.4-4, 1985-GR-XIII.4.8.4-4]
      *> accept: [85, 2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of pb370_use_file_beats_mode, the F1 leg. §1985:VIII.4.8.4 GR5: the procedures of a USE statement
      *> "are executed by the input-output control system after completion of the standard input-output exception routine upon the
      *> unsuccessful execution of an input-output operation"; a. a file-name-1 USE runs for that file, b. an INPUT USE for a file
      *> open in the input mode. The OPEN INPUT of the absent file ends with 35, the one critical status of the run; F1 is named by a USE procedure of its own, which runs although the INPUT procedure, written first, also applies. The
      *> procedure ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor), so the line it
      *> displays shows which procedure ran.
      *> ISO §2023:14.9.49.4 GR5: "Within a given procedure division, a USE
      *> statement specifying file-name-1 takes precedence over any USE
      *> statements specifying an INPUT, OUTPUT, I-O, or EXTEND phrase."
      *> GR3: "The first declarative that satisfies the selection
      *> criteria is executed and no other declaratives are executed",
      *> with a) (file-name-1 specified) examined before b) (not
      *> specified); and GR6 b) runs an INPUT procedure for a file
      *> opened in the input mode "except those files referenced by
      *> file-name-1 in another USE statement specifying the same
      *> condition". The two declaratives are written MODE FIRST, FILE
      *> SECOND, so a selection by source order would run the mode one;
      *> the rule's precedence is by tier, not by order.
      *>   F2  absent, opened INPUT, no file-scoped USE names it: the
      *>       INPUT procedure runs (the control - the mode arm is
      *>       live).
      *>   F1  absent, opened INPUT, named by the file-scoped USE: ONLY
      *>       the file procedure runs, although the INPUT one, written
      *>       first, also matches the mode.
      *> '35' is the §2023:9.1.13.6 GR5 value for OPEN INPUT of an absent
      *> non-optional file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB370UG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "pb370uf-absent-1.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST1.
           SELECT F2 ASSIGN TO "pb370uf-absent-2.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 R1 PIC X(5).
       FD F2.
       01 R2 PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST1 PIC XX.
       01 ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-MODE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
       D-MODE-P.
           DISPLAY "MODE-USE " ST1 " " ST2.
           STOP RUN.
       D-FILE SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       D-FILE-P.
           DISPLAY "FILE-USE " ST1.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "--" TO ST1
           OPEN INPUT F1
           DISPLAY "NOT REACHED"
           STOP RUN.
