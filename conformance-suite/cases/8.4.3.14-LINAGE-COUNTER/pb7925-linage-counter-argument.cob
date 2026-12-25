      *>--- conformance-case
      *> id: pb7925-linage-counter-argument
      *> rules: [GR-8.4.3.14.4-1, SR-8.4.3.1.3-1, 2014-GR-8.4.2.14.3-1]
      *> accept: {from: 2002}
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> ISO §2023:8.4.3.14.4 GR1: LINAGE-COUNTER is an unsigned
      *> integer data item, here of two digits, and OPEN OUTPUT sets
      *> it to 1. It is an identifier (§2023:8.4.3.1.2 Format 10), so
      *> it may be an argument: the alphanumeric formal parameter
      *> receives what a MOVE of it stores, "01", and the numeric one
      *> its value (§2023:14.8.2.3.3 rule 2).
       IDENTIFICATION DIVISION.
       CLASS-ID. PB7925KC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TKALP.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC X(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R.
       END METHOD TKALP.
       IDENTIFICATION DIVISION.
       METHOD-ID. TKNUM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  A PIC 9(4).
       01  R PIC X(4).
       PROCEDURE DIVISION USING A RETURNING R.
           MOVE A TO R.
       END METHOD TKNUM.
       END FACTORY.
       END CLASS PB7925KC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7925PC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB7925KC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LF ASSIGN TO "PB7925PC".
       DATA DIVISION.
       FILE SECTION.
       FD  LF LINAGE IS 10 LINES.
       01  LREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  K USAGE OBJECT REFERENCE FACTORY OF PB7925KC.
       01  R PIC X(4).
       PROCEDURE DIVISION.
           SET K TO PB7925KC
           OPEN OUTPUT LF
           INVOKE K "TKALP" USING BY CONTENT LINAGE-COUNTER
               RETURNING R
           DISPLAY "CONTENT <" R ">"
           INVOKE K "TKALP" USING LINAGE-COUNTER RETURNING R
           DISPLAY "BARE    <" R ">"
           INVOKE K "TKNUM" USING LINAGE-COUNTER RETURNING R
           DISPLAY "NUMERIC <" R ">"
           MOVE K :: "TKALP" (LINAGE-COUNTER) TO R
           DISPLAY "INLINE  <" R ">"
           CLOSE LF
           STOP RUN.
       END PROGRAM PB7925PC.
