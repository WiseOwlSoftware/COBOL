      *>--- conformance-case
      *> id: procedure_header_with_sections_control
      *> rules: [SR-14.2.2-1, 2014-SR-14.2.2-1, 2002-SR-14.1.2-1,
      *>    SR-14.2.2-5, 2014-SR-14.2.2-5, 2002-SR-14.1.2-5,
      *>    SR-14.2.2-6, 2014-SR-14.2.2-6, 2002-SR-14.1.2-6,
      *>    SR-14.2.2-7, 2014-SR-14.2.2-7, 2002-SR-14.1.2-7]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.2.2, FORMATS 1 AND 2 (§2014:14.2.2 and §2002:14.1.2
      *> likewise): the rules of the procedure division header hold for
      *> a division with sections (format 1) as for one without. The
      *> control of the flagged tests
      *> procedure-header-with-sections-...: the header of PDSECS,
      *> followed by a section, keeps SR1, SR5, SR6 and SR7.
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
       PROCEDURE DIVISION USING A B RETURNING R RAISING EC-USER-ONE.
       S1 SECTION.
       P1.
           DISPLAY "SECTIONS".
       P2.
           GOBACK.
       END PROGRAM PDSECS.
