      *>--- conformance-case
      *> id: w85_pb7175_assign_numeric_report
      *> rules: [1985-SR-XIII.2.3.3-3]
      *> source-format: fixed
      *>---
      *> §1985:XIII.2.3.3 SR3: "Literal-1 must be a nonnumeric
      *> literal and must not be a figurative constant". The SELECT
      *> entry of the report file assigns to the numeric literal 5, which the rule
      *> forbids; the legal form is the control of this refusal, the
      *> report file whose ASSIGN names a nonnumeric literal
      *> (pb643_reserve_areas_all_organizations). WiseOwl refuses the
      *> program at 85; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175XIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFL ASSIGN TO 5.
       DATA DIVISION.
       FILE SECTION.
       FD  RFL REPORT IS R-P.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  R-P.
       01  DET TYPE DE.
           02  LINE PLUS 1.
               03  COLUMN 1 PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
