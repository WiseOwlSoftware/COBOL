      *>--- conformance-case
      *> id: pb5978-set-integer-item-cites-sr4-2002
      *> rules: [2002-SR-14.8.35.2-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5978. A refusal at 2002. §2002:14.8.35.2 SR4: "If
      *> identifier-1 references a numeric data item, index-name-2
      *> shall be specified." K is a numeric data item and SET K TO 3
      *> sends an integer, so the program is refused (COBOL2326), and
      *> the message cites the 2002 rule, not the 2023 one
      *> (§2023:14.9.39.3 SR4) it cited before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978S2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           SET K TO 3
           DISPLAY "NOT REFUSED"
           STOP RUN.
