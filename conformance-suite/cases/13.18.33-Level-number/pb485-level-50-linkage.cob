      *>--- conformance-case
      *> id: pb485-level-50-linkage
      *> rules: [2002-SR-13.16.31.2-5, 2014-SR-13.18.33.2-5,
      *>    SR-13.18.33.3-5, SR-8.5.1.3.2-p1, 2014-SR-8.5.1.2.1-p1,
      *>    1985-SR-VI.5.7.3-3, 2002-SR-8.5.1.2.1-p1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: pb485-level-50-linkage-ok
      *> source-format: fixed
      *>---
      *> ISO 13.18.33.3 SR5, the ORDINARY out-of-range case: 50 is one
      *> past the 1 through 49 hierarchy range of 13.18.33.1 and is not
      *> one of the special levels 66, 77 or 88. The linkage section is
      *> the third section SR5 names, and it is the section reached by
      *> BOTH linkage grammar arms (dataDescriptionEntry and the
      *> COBOL-2002 linkageProcedureParameter), so the screen must be
      *> keyed on the section rather than on one entry rule.
      *> kb/Work PB485.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB485N2.
       DATA DIVISION.
       LINKAGE SECTION.
       01  G.
<<     50  X PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
