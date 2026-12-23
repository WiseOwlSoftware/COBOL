      *>--- conformance-case
      *> id: float-decimal-endianness-nonsupport
      *> rules: [GR-13.18.60.4-17, DOC-A.3-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:A.3 item 21: the endianness-phrase of a standard decimal
      *> floating-point usage falls with the usage (item 19). The
      *> phrase is legal source, so it reaches the refusal of the usage
      *> by name and no parse error (DOC-A.3-21).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLDEND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> The control: a provided usage beside the refused one.
       01 C USAGE FLOAT-BINARY-64.
       01 F USAGE FLOAT-DECIMAL-16 HIGH-ORDER-LEFT.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X".
           STOP RUN.
