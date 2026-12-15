*>--- conformance-case
*> id: pb7022-common-not-contained-cites-2002
*> rules: [SR-11.10.3-4]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7022 - a COMMON clause on a program that is contained in no other. COBOL 2002 states the rule as §2002:11.9.2 SR4:
*> "The COMMON clause may be specified only if the program is contained within another program."
*> The refusal (COBOL0887) cites that rule of the edition compiled at, not §2023:11.10.3 SR4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7022C COMMON.
       PROCEDURE DIVISION.
           STOP RUN.
