      *>--- conformance-case
      *> id: pb6608-pointer-call-outermost-85
      *> rules: [GR-13.18.60.4-24, GR-14.9.4.4-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> The program-pointer a CALL may hold the location of a program
      *> in (ISO §2023:13.18.60.4 GR24, §2023:14.9.4.4 GR3) entered the
      *> standard in 2002: the 1985 USAGE clause has no PROGRAM-POINTER
      *> phrase, so at 85 the data description entry is refused, and no
      *> pointer CALL of the 2002 witness pb6608_pointer_call_outermost
      *> exists to run. Fails if 85 accepts the entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6608N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ENTRY "PB6608N".
           STOP RUN.
