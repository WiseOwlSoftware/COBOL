      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4818-header-after-a-report-groups-level-number
      *> rules: [FMT-13.8.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4818.  From 2002 SCREEN is reserved and 13.2.1 prints the SCREEN SECTION after the REPORT SECTION, so
      *> the two words after the level-number are the header a forgotten period ran into, at SCREEN, as the same line is in the
      *> working-storage section (pb4706-entry-name-before-local-storage-section).  It fails if the report group's entry loop
      *> takes SCREEN as the entry's name and reports at SECTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4818A.
       DATA DIVISION.
       REPORT SECTION.
       RD R.
       01 SCREEN SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4818-header-out-of-order-after-a-report-groups-level-number
      *> rules: [FMT-13.8.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4818.  13.2.1 prints the LOCAL-STORAGE SECTION before the REPORT SECTION, so no period lets the header follow:
      *> the plain COBOL0001 at LOCAL-STORAGE, worded as a header out of order after a level-number is at every entry slot
      *> (pb4706-section-out-of-place-after-a-level-number).  It fails if the entry loop takes LOCAL-STORAGE as the entry's name
      *> and reports at SECTION, or if the wording follows which grammar decision met the word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4818C.
       DATA DIVISION.
       REPORT SECTION.
       RD R.
       01 LOCAL-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4818-user-word-before-section-in-a-report-group-at-85
      *> rules: [FMT-13.8.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4818.  At 85 SCREEN is a user-defined word and the format has no such section, so no period helps: the word
      *> is the entry-name and SECTION is the fault, the plain report the working-storage section gives
      *> (pb4706-header-after-a-user-word-at-85).  It fails if the report names a missing period at 85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4818B.
       DATA DIVISION.
       REPORT SECTION.
       RD R.
       01 SCREEN SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
