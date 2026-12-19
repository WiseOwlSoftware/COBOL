      *>--- conformance-case
      *> id: g2-add-sr2-cd-numeric-ws
      *> rules: [2002-SR-14.8.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Derived from g2-add-sr2-cd-numeric: its entries and statements,
      *> its record in WORKING-STORAGE in place of a COMMUNICATION
      *> SECTION. The rules it names are the clauses' own and the
      *> record's section is incidental to them; the communications
      *> facility is an optional element (§2002:A), so this twin is the
      *> portable test. Where the notes below speak of the CD entry,
      *> read the record in WORKING-STORAGE.
      *> §2002:14.8.2.2 SR2 - "Identifier-1 and identifier-2 shall
      *> reference a numeric data item."  The accepted leg: both are
      *> numeric items of a record under a CD entry (§2002:A.1.1.2).
      *> Format 1 ADD CA CB TO CN: §2002:14.8.2.3 GR1, the addends
      *> (CA 10, CB 5) are summed and the sum added to CN (3): 18.
      *> Format 2 ADD CA CN GIVING CG: §2002:14.8.2.3 GR2, 10 + 18 = 28.
      *>   F1 0018
      *>   F2 0028
      *> Fails if numeric CD items are refused as ADD operands or the
      *> sums are wrong.  The refusal legs are
      *> g2-add-sr2-cd-alnum-addend
      *> and g2-add-sr2-cd-alnum-receiver.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ADS2KW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CREC.
           05 CA PIC 9(4).
           05 CB PIC 9(4).
           05 CN PIC 9(4).
           05 CG PIC 9(4).
       01  CN-E PIC ZZZ9.
       01  CG-E PIC ZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 10 TO CA
           MOVE 5 TO CB
           MOVE 3 TO CN
           ADD CA CB TO CN
           MOVE CN TO CN-E
           DISPLAY "F1 " CN-E
           ADD CA CN GIVING CG
           MOVE CG TO CG-E
           DISPLAY "F2 " CG-E
           STOP RUN.
       END PROGRAM G2ADS2KW.
