      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4743-receive-tag-not-message-tag
      *> rules: [SR-14.9.31.3-1]
      *> portable: unverified
      *>---
      *> RECEIVE WS-MSG GIVING WS-MSG WS-LEN. Expected: COBOL6265 (data-name-1 is no message-tag item).
      *> ISO 14.9.31.3 SR1: "Data-name-1 shall be the name of a message-tag data item."
      *>   cite.py: OK  14.9.31.3 1)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE WS-MSG GIVING WS-MSG WS-LEN
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb3568-receive-undefined-operand
      *> rules: [SR-14.9.31.3-2]
      *> portable: unverified
      *>---
      *> RECEIVE FROM WS-TAG GIVING NOSUCH-BUF WS-LEN - identifier-1 names nothing. Expected: COBOL1639.
      *> ISO §2023:14.9.31.3 SR2 - "The data description entries of identifier-1 or any data items subordinate to it
      *> shall not contain the ANY LENGTH clause, ..." - identifier-1 has no data description entry at all.
      *>   cite.py: OK  §2023:14.9.31.3 SR2  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3568R1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TAG PIC X(4).
       01 WS-LEN PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE FROM WS-TAG GIVING NOSUCH-BUF WS-LEN
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4743-receive-giving-based
      *> rules: [SR-14.9.31.3-2]
      *> portable: unverified
      *>---
      *> RECEIVE MT GIVING BUF WS-LEN, BUF being BASED. Expected: COBOL6266.
      *> ISO 14.9.31.3 SR2: identifier-1 "shall not contain ... the BASED clause".
      *>   cite.py: OK  14.9.31.3 2)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       01 BUF     BASED PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE MT GIVING BUF WS-LEN
           END-RECEIVE.
           STOP RUN.
      *>--- test
      *> id: pb4743-receive-length-not-integer
      *> rules: [SR-14.9.31.3-3]
      *> portable: unverified
      *>---
      *> RECEIVE MT GIVING WS-MSG WS-FRAC, WS-FRAC being PIC 9V99. Expected: COBOL6265 (data-name-2 is no integer).
      *> ISO 14.9.31.3 SR3: "Data-name-2 shall be an integer data item of the class numeric."
      *>   cite.py: OK  14.9.31.3 3)  (Syntax rules)
      *> SEND and RECEIVE are the asynchronous messaging facility (Annex A.3 item 4, docs/CONFORMANCE.md section 2): the statement binds, and every operand and syntax rule is asked at bind (kb/Work PB3568, PB4743).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       01 WS-FRAC PIC 9V99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           RECEIVE MT GIVING WS-MSG WS-FRAC
           END-RECEIVE.
           STOP RUN.
