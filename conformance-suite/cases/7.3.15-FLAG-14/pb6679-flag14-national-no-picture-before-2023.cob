      *>--- conformance-case
      *> id: pb6679-flag14-national-no-picture-before-2023
      *> rules: [GR-7.3.15.4-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6679 - the >>FLAG-14 directive and its VALUE-FIG-CON-LENGTH option (§2023:7.3.15.4 GR4 k,
      *> cite.py --check: OK) are COBOL 2023 text: Annex E.2 item 5 lists the compiler-directive words added in
      *> 2023. A COBOL 2014 compilation has no FLAG-14 directive, so the program is refused there
      *> (wiseowl/diagnostics) before any option is read.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6679B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>FLAG-14 VALUE-FIG-CON-LENGTH ON
       01 N USAGE NATIONAL VALUE SPACE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" N "]"
           STOP RUN.
