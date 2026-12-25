      *>--- conformance-case
      *> id: procedure-header-with-sections-raising-other-class
      *> rules: [SR-14.2.2-7, 2014-SR-14.2.2-7, 2002-SR-14.1.2-7]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: procedure_header_with_sections_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR7 (§2014:14.2.2 and §2002:14.1.2 likewise):
      *> "Exception-name-1 shall be a level-3 exception-name for
      *> EC-USER." The rule is of FORMATS 1 AND 2, and a section
      *> follows the marked header (format 1). EC-OO-METHOD is level-3,
      *> but not under EC-USER. Fails if the header is checked without
      *> sections alone.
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
<<     PROCEDURE DIVISION USING A B RETURNING R RAISING EC-OO-METHOD.
       S1 SECTION.
       P1.
           DISPLAY "SECTIONS".
       P2.
           GOBACK.
       END PROGRAM PDSECS.
