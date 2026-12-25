      *>--- conformance-case
      *> id: procedure-header-with-sections-formal-not-in-linkage
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: procedure_header_with_sections_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR1 (§2014:14.2.2 and §2002:14.1.2 likewise):
      *> "Data-name-1 shall be defined as a level 01 entry or a level
      *> 77 entry in the linkage section. A particular user-defined
      *> word shall not appear more than once as data-name-1. The data
      *> description entry for data-name-1 shall not contain a BASED
      *> clause or a REDEFINES clause." The rule is of FORMATS 1 AND 2,
      *> and a section follows the marked header (format 1). K is in
      *> the working-storage section. Fails if the header is checked
      *> without sections alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDSECM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "ABCD".
       01  Y PIC X(4) VALUE "EFGH".
       01  Z PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           CALL "PDSECS" USING X Y RETURNING Z
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM PDSECM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PDSECS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01  A PIC X(4).
       01  A2 REDEFINES A PIC X(4).
       01  B PIC X(4).
       01  R PIC X(4).
       01  R2 REDEFINES R PIC X(4).
<<     PROCEDURE DIVISION USING K B RETURNING R RAISING EC-USER-ONE.
       S1 SECTION.
       P1.
           DISPLAY "SECTIONS".
       P2.
           GOBACK.
       END PROGRAM PDSECS.
