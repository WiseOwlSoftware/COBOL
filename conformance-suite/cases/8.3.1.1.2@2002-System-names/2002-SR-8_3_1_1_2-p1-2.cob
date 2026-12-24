*>--- conformance-case
*> id: 2002-SR-8_3_1_1_2-p1-2
*> rules: [2002-SR-8.3.1.1.2-p1, 2014-SR-8.3.1.1.2-p1, SR-8.3.2.3.1-p1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:8.3.1.1.2 p1: "A system-name is used to communicate with the operating environment. The implementor may define
*> rules for the formation of a system-name that add restrictions to the rules for formation of a COBOL word."
*> §2002:8.3.1.1 p1: "The hyphen or underscore shall not appear as the first or last character in such words." A
*> refusal: the computer-name in the SOURCE-COMPUTER paragraph ends with a hyphen, so it is not a COBOL word, and the
*> implementor may add restrictions but may not take one away. A compiler that takes any text as a system-name accepts
*> it.
*> The later texts have the same rule: §2014:8.3.1.1.2 p1, §2023:8.3.2.3.1 p1.
IDENTIFICATION DIVISION.
PROGRAM-ID. BADSYS.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SOURCE-COMPUTER. SUITE-COMPUTER-.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
