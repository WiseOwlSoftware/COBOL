      *>--- conformance-case
      *> id: procedure-header-returning-is-the-second-formal
      *> rules: [SR-14.2.2-6, 2014-SR-14.2.2-6, 2002-SR-14.1.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: procedure_header_with_sections_control
      *> source-format: fixed
      *>---
      *> §2023:14.2.2 SR6 (§2014:14.2.2 and §2002:14.1.2 likewise):
      *> "Data-name-2 shall not be the same as data-name-1." B is
      *> the second data-name of the USING phrase and the returning
      *> item. Fails if the returning item is compared with the first
      *> data-name of the USING phrase alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503SM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(4) VALUE "ABCD".
       01  Y PIC X(4) VALUE "EFGH".
       01  Z PIC X(4) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-S SECTION.
       MAIN-P.
           CALL "M503SS" USING X Y RETURNING Z
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM M503SM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M503SS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K PIC X(4) VALUE "WORK".
       LINKAGE SECTION.
       01  A PIC X(4).
       01  A2 REDEFINES A PIC X(4).
       01  B PIC X(4).
       01  R PIC X(4).
       01  R2 REDEFINES R PIC X(4).
<<     PROCEDURE DIVISION USING A B RETURNING B RAISING EC-USER-ONE.
       S1 SECTION.
       P1.
           DISPLAY "SECTIONS".
       P2.
           GOBACK.
       END PROGRAM M503SS.
