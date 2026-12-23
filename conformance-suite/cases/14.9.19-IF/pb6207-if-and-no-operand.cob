*>--- conformance-case
*> id: pb6207-if-and-no-operand
*> rules: [FMT-14.9.19.2, 1985-FMT-VI.6.16.2, 2014-SR-8.8.4.2.3-T6.2]
*> source-format: free
*> portable: unverified
*>---
*> kb/Work PB6207. §2023:8.8.4.12.1: a succeeding relation condition may omit its subject (`N > 1 AND < 5`), so after AND the
*> position takes an operand or a relational operator. This IF ends at the separator period right after AND.
*> WHAT THIS PINS: the refusal names the IF statement, the operand it still needs and a relational operator (COBOL5506,
*> 'ends the IF statement where an operand is still due'), not the bare COBOL0001. The case fails if the bare error returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6207I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N > 1 AND .
           STOP RUN.
