      *>--- conformance-case
      *> id: read_into_strong_group_no_record_area
      *> rules: [2002-SR-14.8.29.2-3, 2014-SR-14.9.29.2-2,
      *>    SR-14.9.30.3-2, 2002-GR-14.8.29.3-5, 2014-GR-14.9.29.3-6,
      *>    GR-14.9.30.4-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.3 SR2 (§2002:14.8.29.2 SR3, §2014:14.9.29.2
      *> SR2): "If identifier-1 is a strongly-typed group item, there
      *> shall be at most one record area subordinate to the FD for
      *> file-name-1. This record area, if specified, shall be a
      *> strongly-typed group item of the same type as identifier-1."
      *> The FD of F has no record area, so the rule is met. The READ
      *> statement "proceeds as though there were one record
      *> description entry describing an alphanumeric group item of
      *> the maximum size established by the RECORD clause" (GR6;
      *> 2002: GR5): four characters. Fails if the rule is read as
      *> exactly one record area of the type, as RETURN has it, or if
      *> W does not receive the record.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G7RSN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FW ASSIGN TO "G7RSN.DAT".
           SELECT F ASSIGN TO "G7RSN.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  FW.
       01  FWR PIC X(4).
       FD  F RECORD CONTAINS 4 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  T1 IS TYPEDEF STRONG.
           05 A1 PIC X(3).
           05 A2 PIC X.
       01  W TYPE T1.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT FW.
           MOVE "ABCD" TO FWR.
           WRITE FWR.
           CLOSE FW.
           OPEN INPUT F.
           READ F INTO W AT END DISPLAY "NONE" END-READ.
           DISPLAY "READ " A1 OF W " " A2 OF W.
           CLOSE F.
           STOP RUN.
