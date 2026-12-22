*>--- conformance-case
*> id: pb1401-numeric-function-alphabet-name
*> rules: [2014-SR-8.8.4.1.3.2-3]
*> source-format: free
*> portable: unverified
*>---
      *> ISO 1989:2023 8.8.4.4.3 SR3: "If the alphabet-name-1, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER,
      *> BOOLEAN, or class-name-1 phrase is specified, identifier-1 shall reference a data-item whose usage is
      *> display or national. If identifier-1 is a function-identifier, it shall reference an alphanumeric or
      *> national function." SQRT is a NUMERIC function (15.2 item 4), and alphabet-name-1 is named by SR3
      *> alone (SR4's list omits it), so this is the rule's function sentence speaking (kb/Work PB1401).
      *> COBOL2202. At 85 the alphabet-name class test is itself COBOL-2002, and its edition gate (COBOL0900)
      *> is the one report (kb/Work PB7384; ReportedRuleTests.AlphabetNameClassTest_IsItsGateAloneBelowItsEdition).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1401NEGSR3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF FUNCTION SQRT(4) IS AL DISPLAY "IN-SET" END-IF
           STOP RUN.
