*>--- conformance-case
*> id: pb5978-set-integer-item-cites-sr4-2014
*> rules: [SR-14.9.39.3-4]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB5978. A refusal at 2014. §2014:14.9.35.2 SR4: "If identifier-1 references a numeric data
      *> item, index-name-2 shall be specified" (§2023:14.9.39.3 SR4 the same words). K is a numeric data
      *> item and SET K TO 3 sends an integer, so the program is refused (COBOL2326), and at 2014 the message
      *> cites the 2014 rule, not the 2023 one it cited before the fix.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5978S4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9(4).
       PROCEDURE DIVISION.
           SET K TO 3
           DISPLAY "NOT REFUSED"
           STOP RUN.
