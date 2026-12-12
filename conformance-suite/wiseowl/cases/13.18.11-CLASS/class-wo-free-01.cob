*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3831-validate-class-boolean
*> rules: [FMT-13.18.11.2, SR-13.18.11.3-1, GR-13.18.11.4-1]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> ISO §2023:13.18.11 CLASS clause, general format: CLASS IS { NUMERIC | ALPHABETIC | ALPHABETIC-LOWER |
*> ALPHABETIC-UPPER | BOOLEAN | alphabet-name-1 | class-name-1 }, BOOLEAN underlined - the clause's own
*> keyword, never a user-defined word. The subject is alphanumeric (SR1) and the BOOLEAN class test may be
*> asked of a display item (§2023:8.8.4.4.3 SR3, SR5), so the entry is legal. GR1: "The CLASS clause is
*> ignored during the execution of any statement other than a VALIDATE statement", so the program displays
*> the value its VALUE clause gave the item.
*> kb/Work PB3831: BOOLEAN drew COBOL0901 "'BOOLEAN' is a reserved word ... cannot be used as a
*> user-defined word" instead, because the operand rule had no BOOLEAN arm and the word fell to cobolWord,
*> which refuses a reserved word at 2002 and later. Why this can fail: drop the BOOLEAN arm of
*> validateClassOperand (Core/CobolDeclined.g4) and the compile reports COBOL0901.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DCLCLSBL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B PIC X(1) CLASS IS BOOLEAN VALUE "1".
       PROCEDURE DIVISION.
           DISPLAY WS-B.
           GOBACK.
END PROGRAM DCLCLSBL.
