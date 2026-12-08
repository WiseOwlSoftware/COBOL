      *>--- conformance-case
      *> id: pb6905-recursive-at-85
      *> rules: [GR-13.18.27.4-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6905 - the edition half of
      *>   pb6905_global_of_recursive_container. The RECURSIVE clause is
      *>   2002 and later, so the same container is refused at 85:
      *>   COBOL0885.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905N85 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-X PIC 9(4) GLOBAL VALUE 7.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "PB6905N85I" USING G-X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6905N85I.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       PROCEDURE DIVISION USING N.
       P-PARA.
           ADD 1 TO N
           EXIT PROGRAM.
       END PROGRAM PB6905N85I.
       END PROGRAM PB6905N85.
