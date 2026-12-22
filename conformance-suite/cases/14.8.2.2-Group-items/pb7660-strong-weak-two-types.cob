      *>--- conformance-case
      *> id: pb7660-strong-weak-two-types
      *> rules: [SR-14.8.2.2-2, GR-8.5.3.1-p3, GR-8.5.3.1-p6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7660 - at COBOL-2023 two type declarations that
      *> differ only in the STRONG phrase are two types: "Two type
      *> declarations are considered equivalent when they have the
      *> same type-name, both have the same presence or absence of the
      *> EXTERNAL clause and the STRONG phrase" (cite.py: OK
      *> §2023:8.5.3.1). The
      *> argument MY-PT is a strongly-typed group of PT-TYPE TYPEDEF
      *> STRONG; the prototype's formal is of PT-TYPE TYPEDEF, one
      *> layout, no STRONG phrase. "If either the formal parameter or
      *> the corresponding argument is a strongly-typed group item,
      *> both shall be of the same type" (cite.py: OK §2023:14.8.2.2
      *> SR2), and they are not, so the CALL is refused (COBOL1688).
      *> The same
      *> program is accepted at 2002 and 2014, whose equivalence has no
      *> such conjunct (8.5.3@2002-Types/pb7660_strong_weak_one_type).
      *> WHY IT CAN FAIL. A compiler that drops the conjunct at every
      *> edition, or never compares the STRONG phrase, accepts the CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660RSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  PT-TYPE TYPEDEF.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  LK-PT TYPE PT-TYPE.
       PROCEDURE DIVISION USING LK-PT.
       END PROGRAM PB7660RSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660RMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7660RSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  MY-PT TYPE PT-TYPE.
       PROCEDURE DIVISION.
           MOVE 123 TO PT-X OF MY-PT
           MOVE "ABCD" TO PT-Y OF MY-PT
           CALL "PB7660RSUB" AS PB7660RSUB USING MY-PT
           STOP RUN.
       END PROGRAM PB7660RMAIN.
