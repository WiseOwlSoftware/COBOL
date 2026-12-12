*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb909-entry-statement
*> rules: []
*> portable: unverified
*>---
*> ISO/IEC 1989 defines no ENTRY statement at any edition - a secondary entry point is a vendor extension,
*> and this implementation admits none (§2023:4.2.2: "An implementation shall accept the syntax and provide the
*> functionality for all standard language elements"). It used to bind to the DEFERRAL carrier - a COBOL1756
*> warning promising a feature the standard does not contain - and the program compiled. The ENTRY sits
*> behind a GO TO: the refusal is a COMPILE-TIME verdict, not a property of the executed path. COBOL2269
*> (kb/Work PB909).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB909NENT.
       PROCEDURE DIVISION.
       MAIN.
           GO TO FINISH.
           ENTRY "PB909NENTE".
       FINISH.
           STOP RUN.
