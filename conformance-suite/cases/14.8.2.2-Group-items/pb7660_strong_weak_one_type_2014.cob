      *>--- conformance-case
      *> id: pb7660_strong_weak_one_type_2014
      *> rules: [SR-14.8.2.2-2, 2014-GR-8.5.3-p6]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7660 - two type declarations that differ only in the
      *> STRONG phrase are equivalent at COBOL-2002 and COBOL-2014.
      *> "Two type declarations are considered equivalent when they have
      *> the same type-name, and for each elementary item in one type
      *> declaration there is a corresponding elementary item in the
      *> other type declaration"
      *>   cite.py: OK  §2002:8.5.3 p6;  OK  §2014:8.5.3
      *> Neither edition has COBOL-2023's conjunct "both have the same
      *> presence or absence of the EXTERNAL clause and the STRONG
      *> phrase" (§2023:8.5.3.1), so PT-TYPE TYPEDEF STRONG in the
      *> caller and PT-TYPE TYPEDEF in the prototype and the callee, of
      *> one layout, are one type. The argument is a strongly-typed
      *> group, and "If either the formal parameter or the
      *> corresponding argument is a strongly-typed group item, both
      *> shall be of the same type" (§2002:14.7.1.1 p2; §2014:14.8.1.1)
      *> is met: the CALL conforms and runs. The 2002 leg is
      *> 8.5.3@2002-Types/pb7660_strong_weak_one_type, the refused
      *> 2023 leg 14.8.2.2-Group-items/pb7660-strong-weak-two-types.
      *> WHY EACH LEG CAN FAIL. A compiler that applies the 2023
      *> conjunct at these editions refuses the CALL (COBOL1688). The
      *> callee prints the caller's values (123, ABCD) through its own
      *> declaration of the type and stores 456 and WXYZ, which the
      *> caller prints after the return: a wrong layout or a copy in
      *> place of the reference shows other text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660TSUB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  PT-TYPE TYPEDEF.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  LK-PT TYPE PT-TYPE.
       PROCEDURE DIVISION USING LK-PT.
       END PROGRAM PB7660TSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660TMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB7660TSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF STRONG.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  MY-PT TYPE PT-TYPE.
       01  ED-X  PIC ZZ9.
       PROCEDURE DIVISION.
           MOVE 123 TO PT-X OF MY-PT
           MOVE "ABCD" TO PT-Y OF MY-PT
           CALL "PB7660TSUB" AS PB7660TSUB USING MY-PT
           MOVE PT-X OF MY-PT TO ED-X
           DISPLAY ED-X
           DISPLAY PT-Y OF MY-PT
           STOP RUN.
       END PROGRAM PB7660TMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7660TSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PT-TYPE TYPEDEF.
           05  PT-X  PIC 9(3).
           05  PT-Y  PIC X(4).
       01  ED-X  PIC ZZ9.
       LINKAGE SECTION.
       01  LK-PT TYPE PT-TYPE.
       PROCEDURE DIVISION USING LK-PT.
           MOVE PT-X OF LK-PT TO ED-X
           DISPLAY ED-X
           DISPLAY PT-Y OF LK-PT
           MOVE 456 TO PT-X OF LK-PT
           MOVE "WXYZ" TO PT-Y OF LK-PT
           GOBACK.
       END PROGRAM PB7660TSUB.
