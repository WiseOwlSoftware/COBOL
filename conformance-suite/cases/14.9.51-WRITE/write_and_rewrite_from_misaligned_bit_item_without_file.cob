      *>--- conformance-case
      *> id: write_and_rewrite_from_misaligned_bit_item_without_file
      *> rules: [SR-14.9.51.3-9, 2014-SR-14.9.47.2-9,
      *>    2002-SR-14.8.47.2-9, SR-14.9.35.3-7, 2014-SR-14.9.33.2-6,
      *>    2002-SR-14.8.33.2-7]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.3 SR9 and §2023:14.9.35.3 SR7 (§2014:14.9.47.2
      *> SR9 and §2014:14.9.33.2 SR6, §2002:14.8.47.2 SR9 and
      *> §2002:14.8.33.2 SR7): when identifier-1 references a bit data
      *> item and "the FILE phrase is specified", it shall be "aligned
      *> on a byte boundary".
      *> B2 and B3 begin at the fourth bit of a byte. Both statements
      *> name the record and have no FILE phrase, so the items are
      *> allowed, and the record takes the value of each.
      *> Fails if the alignment is asked of every operand after FROM, or
      *> if the bits are taken from the beginning of the byte.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1031WBM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "m1031wbm.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC 1(8) USAGE BIT.
       WORKING-STORAGE SECTION.
       01 G2.
          05 B1 PIC 1(3) USAGE BIT VALUE B"101".
          05 B2 PIC 1(8) USAGE BIT VALUE B"11110000".
       01 G3.
          05 B0 PIC 1(3) USAGE BIT VALUE B"010".
          05 B3 PIC 1(8) USAGE BIT VALUE B"10100101".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE F-REC FROM B2
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "NO RECORD" END-READ
           IF F-REC = B"11110000" DISPLAY "WRITTEN"
               ELSE DISPLAY "OTHER BITS WRITTEN" END-IF
           REWRITE F-REC FROM B3
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "NO RECORD" END-READ
           IF F-REC = B"10100101" DISPLAY "REWRITTEN"
               ELSE DISPLAY "OTHER BITS REWRITTEN" END-IF
           CLOSE F
           STOP RUN.
