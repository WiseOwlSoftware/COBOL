      *>--- conformance-case
      *> id: pb7660-external-typedef-two-types
      *> rules: [GR-8.5.3.1-1, GR-8.5.3.1-p6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7660 - at COBOL-2023 two type declarations that
      *> differ only in the EXTERNAL clause are two types: "Two type
      *> declarations are considered equivalent when they have the same
      *> type-name, both have the same presence or absence of the
      *> EXTERNAL clause and the STRONG phrase" (cite.py: OK
      *> §2023:8.5.3.1). The caller's MY-P and the prototype's LK-P are
      *> both of XP-TYPE, a data-pointer restricted to XT-TYPE; the
      *> caller's XT-TYPE is an EXTERNAL type declaration and the
      *> prototype's is not, one layout. A restricted pointer passed by
      *> reference conforms only to one "restricted and of the same
      *> type" (§2023:14.8.2.3.2), so the CALL is refused (COBOL1688).
      *> No earlier edition has this leg: an EXTERNAL type declaration
      *> is a COBOL-2023 introduction ("The EXTERNAL clause shall not be
      *> specified in the same data description entry as the REDEFINES,
      *> TYPEDEF, or BASED clause", cite.py: OK §2002:13.14.2 SR5).
      *> The catalog has no row for the equivalence sentence itself;
      *> GR-8.5.3.1-1 is the row of the same paragraph's rule list.
      *> WHY IT CAN FAIL. A compiler that never compares the EXTERNAL
      *> clause of the declarations accepts the CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660XSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  XT-TYPE TYPEDEF.
           05  XT-X  PIC 9(3).
       01  XP-TYPE TYPEDEF USAGE POINTER TO XT-TYPE.
       01  LK-P TYPE XP-TYPE.
       PROCEDURE DIVISION USING LK-P.
       END PROGRAM PB7660XSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660XMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7660XSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XT-TYPE IS TYPEDEF IS EXTERNAL.
           05  XT-X  PIC 9(3).
       01  XP-TYPE TYPEDEF USAGE POINTER TO XT-TYPE.
       01  MY-P TYPE XP-TYPE.
       PROCEDURE DIVISION.
           SET MY-P TO NULL
           CALL "PB7660XSUB" AS PB7660XSUB USING MY-P
           STOP RUN.
       END PROGRAM PB7660XMAIN.
