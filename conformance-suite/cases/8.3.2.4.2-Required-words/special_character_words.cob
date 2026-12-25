*>--- conformance-case
*> id: special_character_words
*> rules: [SR-8.3.2.4.2-2]
*> accept: {from: 2023}
*> source-format: free
*>---
*> §2023:8.3.2.4.2 item 2: the table of the special character words and their meanings. Each word but the comment indicator, the
*> relational words and the pseudo-text delimiter is used once with a result that no other word of the table gives:
*>  ARITHMETIC  2 ** 3 / 4 * 5 - 1 + 6 = 8 / 4 * 5 + 5 = 15 (§2023:8.8.1.2: exponentiation, then * and /, then + and -);
*>              - 3 - + 4 = -7 with the unary words, and = assigns in COMPUTE.
*>  RELATIONAL  A = 1 and B = 2. The truth of each word for the pairs (A B), (B A), (A A) in this order, T or F.
*>              No two of the six rows are equal.
*>  &           "AB" & "CD" is one literal of 4 characters.
*>  ==          the pseudo-text delimiters of the REPLACE statement: WORD1 becomes the literal.
*>  >>          the indicator of the directives that select the text of the line.
*>  ::          the inline invocation of the factory method GREET.
*>  *>          the inline comment on the line of the first DISPLAY, which is no part of the statement.
>>DEFINE CHOICE AS 2
IDENTIFICATION DIVISION.
PROGRAM-ID. S23SCW.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS S23SCC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 N PIC S9(3).
01 NE PIC -(3)9.
01 PAIRS VALUE "122111".
    05 PAIR OCCURS 3.
        10 A PIC 9.
        10 B PIC 9.
01 K PIC 9.
01 R PIC X(3).
01 W PIC X(5).
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE N = 2 ** 3 / 4 * 5 - 1 + 6
    MOVE N TO NE
    DISPLAY "ARITHMETIC " NE *> DISPLAY "A COMMENT"
    COMPUTE N = - 3 - + 4
    MOVE N TO NE
    DISPLAY "UNARY      " NE
    MOVE "FFF" TO R
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3 IF A(K) > B(K) MOVE "T" TO R(K:1) END-IF END-PERFORM
    DISPLAY ">  " R
    MOVE "FFF" TO R
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3 IF A(K) < B(K) MOVE "T" TO R(K:1) END-IF END-PERFORM
    DISPLAY "<  " R
    MOVE "FFF" TO R
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3 IF A(K) = B(K) MOVE "T" TO R(K:1) END-IF END-PERFORM
    DISPLAY "=  " R
    MOVE "FFF" TO R
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3 IF A(K) >= B(K) MOVE "T" TO R(K:1) END-IF END-PERFORM
    DISPLAY ">= " R
    MOVE "FFF" TO R
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3 IF A(K) <= B(K) MOVE "T" TO R(K:1) END-IF END-PERFORM
    DISPLAY "<= " R
    MOVE "FFF" TO R
    PERFORM VARYING K FROM 1 BY 1 UNTIL K > 3 IF A(K) <> B(K) MOVE "T" TO R(K:1) END-IF END-PERFORM
    DISPLAY "<> " R
    DISPLAY "AB" & "CD"
    REPLACE ==WORD1== BY =="REPLACED"==.
    DISPLAY WORD1
    REPLACE OFF.
>>IF CHOICE = 1
    DISPLAY "FIRST TEXT"
>>ELSE
    DISPLAY "SECOND TEXT"
>>END-IF
    MOVE S23SCC :: "GREET" TO W
    DISPLAY W
    STOP RUN.
END PROGRAM S23SCW.
IDENTIFICATION DIVISION.
CLASS-ID. S23SCC.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
METHOD-ID. GREET.
DATA DIVISION.
LINKAGE SECTION.
01 L PIC X(5).
PROCEDURE DIVISION RETURNING L.
    MOVE "HELLO" TO L.
END METHOD GREET.
END FACTORY.
END CLASS S23SCC.
