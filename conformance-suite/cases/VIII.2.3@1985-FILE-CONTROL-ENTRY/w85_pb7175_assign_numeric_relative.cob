      *>--- conformance-case
      *> id: w85_pb7175_assign_numeric_relative
      *> rules: [1985-SR-VIII.2.3.3-3]
      *> source-format: fixed
      *>---
      *> §1985:VIII.2.3.3 SR3: "Literal-1 must be a nonnumeric
      *> literal and must not be a figurative constant". The SELECT
      *> entry of the relative file assigns to the numeric literal 5, which the rule
      *> forbids; the legal form is the control of this refusal, the
      *> relative file whose ASSIGN names a nonnumeric literal
      *> (pb643_reserve_areas_all_organizations). WiseOwl refuses the
      *> program at 85; a compiler that accepts it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85P7175VIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RFL ASSIGN TO 5
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  RFL.
       01  RRC PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           STOP RUN.
