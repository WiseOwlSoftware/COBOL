      *>--- conformance-case
      *> id: file_phrase_operand_keeps_its_description
      *> rules: [GR-14.9.51.4-8, 2014-GR-14.9.47.3-6,
      *>    2002-GR-14.8.47.3-5, GR-14.9.35.4-9, 2014-GR-14.9.33.3-8,
      *>    2002-GR-14.8.33.3-8]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35, A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.47.3 GR5 and §2002:14.8.33.3 GR8: with the FILE
      *> phrase the record is implicit-record-1, treated "as though
      *> implicit-record-1 were a record description entry
      *> subordinate to the file description entry having the same
      *> description as identifier-1". The later editions have the
      *> same rules.
      *> The operand is a signed number whose sign is a character of
      *> its own; the file describes an alphanumeric record. The
      *> record has the sign and the nine digits of the operand.
      *> Fails if the operand is moved to the record that the file
      *> describes: such a move leaves the separate sign out
      *> (§2002:14.8.24.3 GR4a) and gives nine digits and a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FPHOPKD.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "fphopkd.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  S PIC S9(9) SIGN IS LEADING SEPARATE CHARACTER.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE -12 TO S
           WRITE FILE F FROM S
           WRITE FILE F FROM "OLD-RECORD"
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "NO RECORD" END-READ
           READ F AT END DISPLAY "NO RECORD" END-READ
           MOVE 34 TO S
           REWRITE FILE F FROM S
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "WRITTEN   [" F-REC "]"
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "REWRITTEN [" F-REC "]"
           CLOSE F
           STOP RUN.
