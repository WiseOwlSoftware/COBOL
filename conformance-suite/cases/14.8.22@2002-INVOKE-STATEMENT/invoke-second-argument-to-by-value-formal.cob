      *>--- conformance-case
      *> id: invoke-second-argument-to-by-value-formal
      *> rules: [2002-SR-14.8.22.2-5, 2014-SR-14.9.22.2-5,
      *>    SR-14.9.23.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: invoke-second-argument-to-by-value-formal-ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.22.2 SR5 a) (§2014:14.9.22.2 SR5, §2023:14.9.23.3
      *> SR5): "If a BY CONTENT or BY REFERENCE phrase is specified for
      *> an argument, a BY REFERENCE phrase shall be specified or
      *> implied for the corresponding formal parameter in the procedure
      *> division header." The first argument complies; the second is BY
      *> CONTENT and its formal parameter BY VALUE. Fails if only the
      *> first argument is compared with its formal parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. IVSAK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC 9(4).
       01 P2 PIC 9(4).
       PROCEDURE DIVISION USING BY REFERENCE P1 BY VALUE P2.
       MAIN-PARA.
           ADD P2 TO P1.
       END METHOD M.
       END OBJECT.
       END CLASS IVSAK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IVSAP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS IVSAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IVSAK.
       01 N PIC 9(4) VALUE 1.
       01 K PIC 9(4) VALUE 2.
       01 N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE IVSAK "NEW" RETURNING O.
<<         INVOKE O "M" USING BY REFERENCE N BY CONTENT K.
           MOVE N TO N-E.
           DISPLAY N-E.
           STOP RUN.
       END PROGRAM IVSAP.
