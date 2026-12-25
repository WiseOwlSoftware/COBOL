      *>--- conformance-case
      *> id: validation-entry-of-an-any-length-item
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validation-entry-of-an-any-length-item-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR24, of formats 3 and 4 (§2014:13.16.2 SR24,
      *> §2002:13.14.2 SR22): a level 88 entry may follow any entry
      *> except "f) A data item described with the ANY LENGTH
      *> clause."
      *> AL has that clause. The marked entry has the format 4,
      *> without a condition-name. A compiler that applies the rule
      *> to condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEANY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ARG PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "VEANYS" USING ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VEANYS.
       DATA DIVISION.
       LINKAGE SECTION.
       01  AL PIC X ANY LENGTH.
<<         88  VALUE "AAA" IS INVALID.
       PROCEDURE DIVISION USING AL.
       MAIN-P.
           DISPLAY "OK"
           GOBACK.
       END PROGRAM VEANYS.
       END PROGRAM VEANY.
