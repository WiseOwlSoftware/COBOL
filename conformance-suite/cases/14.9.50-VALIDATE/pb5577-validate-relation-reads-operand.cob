      *>--- conformance-case
      *> id: pb5577-validate-relation-reads-operand
      *> rules: [GR-14.9.50.4-6]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1: where a default value is established
      *> for an item, "any subsequent reference to that data item during
      *> the execution of the current VALIDATE statement uses the default
      *> value rather than the actual content of the item". An INVALID
      *> clause whose condition reads an element of the operand would
      *> read that default, which is not yet substituted
      *> (docs/rearchitecture/DESIGN-validate-facility.md section 6), so
      *> the VALIDATE statement is refused (COBOL7363), never run on the
      *> content. The statement is the only reason for the refusal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-LOW  PIC 9(2) VALUE 1.
          05 WS-HIGH PIC 9(2) VALUE 2 INVALID WHEN WS-HIGH < WS-LOW.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE WS-REC.
           STOP RUN.
