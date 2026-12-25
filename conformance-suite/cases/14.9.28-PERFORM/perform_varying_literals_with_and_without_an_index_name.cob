*>--- conformance-case
*> id: perform_varying_literals_with_and_without_an_index_name
*> rules: [SR-14.9.28.3-4, 2014-SR-14.9.27.2-5, 2002-SR-14.8.27.2-5, SR-14.9.28.3-5, 2014-SR-14.9.27.2-6,
*>    2002-SR-14.8.27.2-6]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.28.3 SR4 and SR5 (§2014:14.9.27.2 SR5, SR6; §2002:14.8.27.2 SR5, SR6) ask for integers in the FROM and BY
*> phrases "If an index-name is specified" in the VARYING, AFTER or FROM phrase.
*> A and B: no index-name is specified, so the literals 0.5 in FROM and BY, the varied item V and the item F in FROM may
*> all have a fractional part: V is 0.5, 1.0 and 1.5. C: the FROM phrase has an index-name, and "The literal in the
*> associated BY phrase shall be an integer" (SR5 c), which -1 is: N is 3 and 2, and 1 ends the statement.
*> Fails if integers are required in every VARYING phrase, or if a negative literal is refused with an index-name in
*> FROM.
IDENTIFICATION DIVISION.
PROGRAM-ID. PFVLIDX.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 T.
   05 TE PIC X OCCURS 5 TIMES INDEXED BY IX.
01 V PIC 9V9.
01 V-E PIC 9.9.
01 F PIC 9V9 VALUE 0.5.
01 N PIC 9.
01 N-E PIC X.
PROCEDURE DIVISION.
MAIN-P.
    PERFORM SHOW-A VARYING V FROM 0.5 BY 0.5 UNTIL V > 1.5
    PERFORM SHOW-B VARYING V FROM F BY 0.5 UNTIL V > 1.5
    SET IX TO 3
    PERFORM SHOW-C VARYING N FROM IX BY -1 UNTIL N < 2
    STOP RUN.
SHOW-A.
    MOVE V TO V-E
    DISPLAY "A " V-E.
SHOW-B.
    MOVE V TO V-E
    DISPLAY "B " V-E.
SHOW-C.
    MOVE N TO N-E
    DISPLAY "C " N-E.
