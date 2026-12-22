      *>--- conformance-case
      *> id: 2002-DOC-B_1-179
      *> rules: [2002-DOC-B.1-179]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.3 GR15 with docs/conformance DOC-A.1-216: a
      *> data-pointer is 8 bytes and has no alignment. A strongly-
      *> typed group of X(3), a pointer and X(2) is 13 bytes long, so
      *> no slack byte precedes or follows the pointer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PTR1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG TYPEDEF STRONG.
          05 A PIC X(3).
          05 P USAGE POINTER.
          05 B PIC X(2).
       01 G TYPE TG.
       01 N PIC 999.
       PROCEDURE DIVISION.
           MOVE FUNCTION BYTE-LENGTH(G) TO N
           DISPLAY "LEN=" N
           MOVE FUNCTION BYTE-LENGTH(P OF G) TO N
           DISPLAY "P=" N
           STOP RUN.
