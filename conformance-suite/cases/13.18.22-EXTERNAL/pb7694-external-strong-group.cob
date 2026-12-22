      *>--- conformance-case
      *> id: pb7694-external-strong-group
      *> rules: [SR-13.18.22.3-5, 2014-SR-13.18.22.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7694. COBOL-2014 has the COBOL-2002 rule: "The
      *> EXTERNAL clause shall not be specified for a data item of
      *> class object or pointer or for a strongly-typed group item"
      *> (§2014:13.18.22.2 SR4). COBOL-2023 allows such a record when
      *> its type declaration is external, and ST is not: "When a
      *> record description is an external item, any associated type
      *> declaration that is strongly typed shall also be external"
      *> (§2023:13.18.22.3 SR5). The 2002 edition is
      *> g2-external-strong-group.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7694SG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ST TYPEDEF STRONG.
          05 A PIC X(3).
       01 R TYPE ST EXTERNAL.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
