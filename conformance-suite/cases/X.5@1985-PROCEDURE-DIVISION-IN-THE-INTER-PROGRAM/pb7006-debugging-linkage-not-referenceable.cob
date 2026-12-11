      *>--- conformance-case
      *> id: pb7006-debugging-linkage-not-referenceable
      *> rules: [1985-GR-X.5.1-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7006. §1985:X.5.1 GR4 (cite.py --check: OK): Linkage
      *> items may be referenced within the Procedure Division "if, and
      *> only if" they meet the rule's legs. L2 is in none (it is no
      *> USING operand, no subordinate of one, no redefinition or
      *> renaming of one), and the name of identifier-1 of USE FOR
      *> DEBUGGING is written in a Procedure Division statement, an
      *> explicit reference (§1985:IV.4.4.1, cite.py --check: OK): the
      *> program is refused with COBOL2746.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006D.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L1 PIC X(4).
       01  L2 PIC X(4).
       PROCEDURE DIVISION USING L1.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF L2.
       D1P.
           DISPLAY "DBG".
       END DECLARATIVES.
       P1 SECTION.
       P1P.
           MOVE "ABCD" TO L1.
           EXIT PROGRAM.
