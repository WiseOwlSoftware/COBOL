      *>--- conformance-case
      *> id: pb7498-length-of-container-local-refused
      *> rules: [GR-8.4.6.2.1-3, SR-13.10.3-11]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7498 - the converse: "A local name may be referenced
      *> only in the source element in which it is declared" (cite.py
      *> --check "§2023:8.4.6.2.1 p1" -> OK). L-NAME is OUTER's and not
      *> GLOBAL, so INNER's constant entry names no data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  L-NAME  PIC X(5).
       PROCEDURE DIVISION.
           CALL "INNER"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C-LEN CONSTANT AS LENGTH OF L-NAME.
       PROCEDURE DIVISION.
           DISPLAY C-LEN
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM OUTER.
