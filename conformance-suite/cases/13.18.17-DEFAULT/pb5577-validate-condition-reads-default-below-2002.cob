      *>--- conformance-case
      *> id: pb5577-validate-condition-reads-default-below-2002
      *> rules: [GR-13.18.17.4-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1 reads a default value the DEFAULT
      *> clause establishes, a clause of the VALIDATE facility, which
      *> COBOL-2002 introduced (§2002:13.16.16). At --std 85 the clause
      *> is refused by name (COBOL0900, naming its introduction). From
      *> 2002 the program is built:
      *> pb5577-validate-condition-reads-default.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577DB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
          05 QTY PIC 99 DEFAULT 10.
          05 LIM PIC 99 VALUE 5.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY QTY LIM.
           STOP RUN.
