      *>--- conformance-case
      *> id: pb544-message-tag-beside-usage-gated
      *> rules: [GR-13.18.60.4-9]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> MESSAGE-TAG is a USAGE of COBOL-2023 (§2023:13.18.60.4 GR9).
      *> Below it the entry names a usage the edition does not have,
      *> which is the edition gate's refusal, COBOL0900, whatever other
      *> USAGE clause stands beside it and in whichever order. The 2023
      *> rule that MESSAGE-TAG excludes the others (§2023:13.18.60.3
      *> SR21) is not one of these editions; that it is not reported
      *> there is held by MessageTagIntroductionGateTests.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB544GT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG USAGE DISPLAY PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
