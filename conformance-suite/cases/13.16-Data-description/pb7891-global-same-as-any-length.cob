      *>--- conformance-case
      *> id: pb7891-global-same-as-any-length
      *> rules: [SR-13.16.3-17, 2002-SR-13.14.2-16,
      *>    2014-SR-13.16.2-17, GR-13.18.49.4-1,
      *>    2002-GR-13.16.47.3-1, 2014-GR-13.18.49.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7891.
      *> §2023:13.16.3 SR17: with the ANY LENGTH clause "the only other
      *> clauses permitted are" the level-number, entry-name, PICTURE
      *> and USAGE clauses, and from COBOL 2014 VALUE. B takes the
      *> clause of A (§2023:13.18.49.4 GR1) and writes GLOBAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7891E.
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUB1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X ANY LENGTH.
       01 B GLOBAL SAME AS A.
       PROCEDURE DIVISION USING A B.
       SUB-PARA.
           GOBACK.
       END PROGRAM SUB1.
       END PROGRAM PB7891E.
