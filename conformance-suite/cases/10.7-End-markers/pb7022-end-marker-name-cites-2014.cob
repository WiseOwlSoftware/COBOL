*>--- conformance-case
*> id: pb7022-end-marker-name-cites-2014
*> rules: [SR-10.7.3-2, 2014-SR-10.7.2-2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB7022 - the end marker names another program than the PROGRAM-ID paragraph it ends. COBOL 2014 states the rule
*> as §2014:10.7.2 SR2: "Program-name-1 shall be identical to the program-name declared in a preceding PROGRAM-ID paragraph."
*> The refusal (COBOL2793) cites that rule of the edition compiled at, not §2023:10.7.3 SR2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7022E.
       PROCEDURE DIVISION.
           STOP RUN.
       END PROGRAM PB7022F.
