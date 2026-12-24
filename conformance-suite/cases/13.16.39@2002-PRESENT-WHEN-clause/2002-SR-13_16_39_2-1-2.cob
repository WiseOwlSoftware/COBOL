*>--- conformance-case
*> id: 2002-SR-13_16_39_2-1-2
*> rules: [2002-SR-13.16.39.2-1, 2014-SR-13.18.41.2-1, SR-13.18.41.3-1]
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.39.2 SR1: "The PRESENT WHEN clause shall not be specified for a strongly-typed group item or any item
*> subordinate to a strongly-typed group item." A refusal: an item of a type that is declared with TYPEDEF STRONG has a
*> PRESENT WHEN clause, and a group has that type. A compiler that accepts it fails.
*> The later texts have the same rule: §2014:13.18.41.2 SR1, §2023:13.18.41.3 SR1.
IDENTIFICATION DIVISION.
PROGRAM-ID. PWSTRONG.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  SW PIC 9 VALUE 1.
01  T-REC TYPEDEF STRONG.
    05  T-A PIC X(3) PRESENT WHEN SW = 1.
    05  T-B PIC X(3).
01  G TYPE T-REC.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY "ACCEPTED"
    STOP RUN.
