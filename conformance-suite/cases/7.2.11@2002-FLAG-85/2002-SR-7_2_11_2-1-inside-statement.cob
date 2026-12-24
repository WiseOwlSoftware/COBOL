*>--- conformance-case
*> id: 2002-SR-7_2_11_2-1-inside-statement
*> rules: [2002-SR-7.2.11.2-1]
*> accept: [2002, 2014]
*> source-format: free
*>---
*> §2002:7.2.11.2 SR1: the FLAG-85 directive may be specified only
*> between clauses in divisions other than the procedure division and
*> only between statements in the procedure division. One directive is
*> between two clauses and one between two statements (both legal); the
*> third sits inside the DISPLAY statement, which a warning naming its
*> line reports (§2002:3.1.1). The program still runs. That the two
*> legal placements draw nothing is asserted by Flag85DirectiveTests.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F85PL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 A PIC 99
>>FLAG-85 ALL OFF
   VALUE 1.
PROCEDURE DIVISION.
    DISPLAY "OK"
>>FLAG-85 ALL OFF
    DISPLAY
>>FLAG-85 ALL OFF
       "OK"
    STOP RUN.
