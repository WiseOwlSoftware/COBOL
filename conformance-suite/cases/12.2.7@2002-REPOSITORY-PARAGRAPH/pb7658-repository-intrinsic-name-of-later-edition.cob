      *>--- conformance-case
      *> id: pb7658-repository-intrinsic-name-of-later-edition
      *> rules: [2002-FMT-12.2.7.1, 2002-GR-8.3.1.1.5-p1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7658. The intrinsic format of the function-specifier
      *> (§2002:12.2.7.1) is FUNCTION { intrinsic-function-name-1 } ...
      *> INTRINSIC, and "An intrinsic-function-name is a COBOL word that
      *> identifies a specific intrinsic function. The list of intrinsic
      *> function names is given in 8.11" (§2002:8.3.1.1.5 -> cite.py
      *> OK). The §2002:8.11 list ("The following is the list of
      *> intrinsic function names" -> cite.py OK) has UPPER-CASE but no
      *> TRIM: TRIM is a COBOL-2014 function (§2014:15.89). So TRIM
      *> names no intrinsic function at COBOL-2002 and cannot be listed.
      *> The same program without TRIM in the list is legal, so the only
      *> defect is that name. FAILS if the specifier takes any word: the
      *> compiler accepted it (exit 0). Expected: COBOL1502, which names
      *> the edition that introduced TRIM. At COBOL-2014 the list is
      *> legal (12.3.8-REPOSITORY/
      *> pb7658_repository_intrinsic_2014_name).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7658A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION UPPER-CASE TRIM INTRINSIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY UPPER-CASE(W)
           STOP RUN.
