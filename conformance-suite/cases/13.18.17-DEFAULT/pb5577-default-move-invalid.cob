      *>--- conformance-case
      *> id: pb5577-default-move-invalid
      *> rules: [SR-13.18.17.3-2, 2014-SR-13.18.17.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.3 SR2 (ISO/IEC 1989:2002 §13.16.16.2 SR2):
      *> literal-1 or identifier-1 "shall be valid as a sending operand for
      *> a MOVE statement specifying the subject of the entry as the
      *> receiving operand". A numeric literal does not move to an
      *> alphabetic item (§2023:14.9.25.3 SR10), so the clause is refused
      *> through the MOVE statement's own screen, COBOL0819.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5577DM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IN-REC.
          05 IN-A     PIC A(2) DEFAULT 5.
       PROCEDURE DIVISION.
           DISPLAY "UNREACHABLE"
           STOP RUN.
