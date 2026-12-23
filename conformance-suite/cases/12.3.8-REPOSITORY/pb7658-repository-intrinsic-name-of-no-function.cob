      *>--- conformance-case
      *> id: pb7658-repository-intrinsic-name-of-no-function
      *> rules: [FMT-12.3.8.2, GR-8.3.2.6-p1, 2014-GR-8.3.1.1.5-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7658. The intrinsic format of the function-specifier
      *> (§2023:12.3.8.2) lists intrinsic-function-names, and "An
      *> intrinsic-function-name is a COBOL word that identifies a
      *> specific intrinsic function. The list of intrinsic function
      *> names is given in 8.11" (§2023:8.3.2.6; §2002:8.3.1.1.5;
      *> §2014:8.3.1.1.5 -> cite.py OK). NO-SUCH-FUNCTION is on no
      *> edition's 8.11 list, so it is no intrinsic-function-name and
      *> cannot be listed. The same program without it is legal, so the
      *> only defect is that name. FAILS if the specifier takes any
      *> word: the compiler accepted it (exit 0) at every edition.
      *> Expected: COBOL1501 at every edition that has the REPOSITORY
      *> paragraph.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7658C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE NO-SUCH-FUNCTION INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY UPPER-CASE(W)
           STOP RUN.
