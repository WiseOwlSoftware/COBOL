      *>--- conformance-case
      *> id: float-decimal-34-nonsupport
      *> rules: [GR-13.18.60.4-18, DOC-A.3-19]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.3 item 19 makes the standard decimal floating-point
      *> usages processor-dependent. .NET has no ISO/IEC 60559
      *> decimal128 type, so FLOAT-DECIMAL-34 is not provided and is
      *> refused by name (DOC-A.3-19).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLD34.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> The control: a provided usage beside the refused one.
       01 C USAGE FLOAT-BINARY-64.
       01 F USAGE FLOAT-DECIMAL-34.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           STOP RUN.
