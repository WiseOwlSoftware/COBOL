      *>--- conformance-case
      *> id: pb7006-file-status-linkage-not-referenceable
      *> rules: [SR-13.7.3-4, 1985-GR-X.5.1-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7006. §1985:X.5.1 GR4 (cite.py --check: OK): Linkage
      *> items may be referenced within the Procedure Division "if, and
      *> only if" they meet the rule's legs; §2023:13.7.3 SR4 is the
      *> same rule. LFS is the FILE STATUS item of F1 and is in no leg
      *> (it is no USING operand, no subordinate of one, no redefinition
      *> or renaming of one). §1985:VII.2.5.4 GR1 (cite.py --check: OK)
      *> makes the item "always updated to contain the value of the I-O
      *> status whenever the I-O status is updated", so OPEN F1 and
      *> CLOSE F1 reference it implicitly (§1985:IV.4.4.1: an implicit
      *> reference occurs when the item is referenced by a Procedure
      *> Division statement without being named): the program is
      *> refused with COBOL2746. The control, pb7006-file-status-linkage-
      *> using-operand, names LFS in the USING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7006N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB7006N.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS LFS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1R PIC X(4).
       LINKAGE SECTION.
       01  L1 PIC X(4).
       01  LFS PIC XX.
       PROCEDURE DIVISION USING L1.
       P1.
           OPEN OUTPUT F1.
           CLOSE F1.
           EXIT PROGRAM.
