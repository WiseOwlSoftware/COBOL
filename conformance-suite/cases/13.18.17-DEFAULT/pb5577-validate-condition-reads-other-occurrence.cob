      *>--- conformance-case
      *> id: pb5577-validate-condition-reads-other-occurrence
      *> rules: [GR-13.18.17.4-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.17.4 GR1: a condition the VALIDATE statement
      *> evaluates after stage one reads the default value established
      *> for an element of the operand. The operand here is one
      *> occurrence of a table, ENT (2), and TAG's INVALID clause reads
      *> QTY (1), an occurrence a reference may name outside the
      *> operand, whose default this stage does not read
      *> (docs/rearchitecture/DESIGN-validate-facility.md section 6).
      *> The statement is refused (COBOL7363), never run on the
      *> content. The statement is the only reason for the refusal;
      *> pb5577-validate-condition-reads-default is the built form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5577RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ENT OCCURS 2.
             10 QTY PIC 99 DEFAULT 10.
             10 TAG PIC X INVALID WHEN QTY (1) > 5.
       PROCEDURE DIVISION.
       MAIN-P.
           VALIDATE ENT (2).
           STOP RUN.
