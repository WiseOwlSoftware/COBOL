      *>--- conformance-case
      *> id: 2014-SR-8_10-T1_58
      *> rules: [2014-SR-8.10-T1.58]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.10 Table 1 row 58: REVERSE-VIDEO is a keyword in the
      *> SET statement of format 6. The line that writes it is legal
      *> COBOL-2014 of an optional element, the screen handling of
      *> §2014:A.4.1, which WiseOwl COBOL does not support
      *> (docs/CONFORMANCE.md section 5). WiseOwl COBOL recognizes the
      *> keyword there and refuses the element with COBOL1707; a
      *> compiler that supports screen handling accepts the program, so
      *> this test is of WiseOwl COBOL alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R084SA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X VALUE "A".
       SCREEN SECTION.
       01 SG.
          05 SI1 PIC X FROM WS-X.
       PROCEDURE DIVISION.
           SET SG ATTRIBUTE REVERSE-VIDEO ON.
           STOP RUN.
       END PROGRAM R084SA.
