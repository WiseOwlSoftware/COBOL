*>--- conformance-case
*> id: pb658-numval-numeric-edited-argument
*> rules: [AR-15.67.3-1, RV-15.6-T21.61, 2014-AR-15.62.2-1, 2002-AR-15.54.2-1]
*> flag: {kind: syntax, at: {from: 2002}, why: "The argument rule states the category of an argument, and the syntax rule
*>    of the function-identifier on the number, class, category and type of the arguments sends to it"}
*> control: pb658-numval-numeric-edited-argument-control
*> source-format: free
*>---
*> §2023:15.67.3 AR1 (§2014:15.62.2 AR1, §2002:15.54.2 AR1): "Argument-1 shall be an alphanumeric or national literal or
*> an alphanumeric or national data item whose content has one of the following two formats". The words name the
*> category: "Use of the name of a data class or data category in the rules of COBOL refers to the category unless class
*> is specifically indicated" (§2023:8.5.2.1). ED is numeric-edited: its class is alphanumeric, its category is not. Its
*> content, 25 after a space, has the format. Fails if the check asks for the class of the argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB658NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ED PIC ZZ9.
       01 R PIC 9(4).
       PROCEDURE DIVISION.
           MOVE 25 TO ED
           COMPUTE R = FUNCTION NUMVAL(ED) *> <<
           STOP RUN.
