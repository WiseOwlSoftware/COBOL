      *>--- conformance-case
      *> id: float-binary-128-nonsupport
      *> rules: [GR-13.18.60.4-16, DOC-A.3-17]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.3 item 17 makes the standard binary floating-point
      *> usages processor-dependent. .NET has no ISO/IEC 60559
      *> binary128 type, so FLOAT-BINARY-128 is not provided and is
      *> refused by name (DOC-A.3-17; §2023:4.2.6: no executable code is
      *> required of an unsupported element).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLB128.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> The control: a provided usage beside the refused one.
       01 C USAGE FLOAT-BINARY-64.
       01 F USAGE FLOAT-BINARY-128.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           STOP RUN.
