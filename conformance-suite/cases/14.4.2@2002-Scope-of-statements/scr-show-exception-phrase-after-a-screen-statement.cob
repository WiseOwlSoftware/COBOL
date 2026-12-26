*>--- conformance-case
*> id: scr-show-exception-phrase-after-a-screen-statement
*> rules: [2002-GR-14.4.2.2-p2, 2014-GR-14.5.2.2-p2, GR-14.5.3.3-p2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-show-exception-phrase-after-a-screen-statement.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:14.4.2.2: "Any phrase encountered is the next phrase of the most-recently preceding unterminated statement
*> with which that phrase may be syntactically associated." The screen formats of ACCEPT and DISPLAY print the
*> phrases ON EXCEPTION and NOT ON EXCEPTION (§2002:14.8.1.1 Format 3, §2002:14.8.10.1 Format 2); the formats that
*> write an identifier print neither. So a NOT ON EXCEPTION phrase that follows an ACCEPT or DISPLAY statement inside
*> the ON EXCEPTION phrase of a CALL is the phrase of the ACCEPT or DISPLAY when its operand is a screen-name, and
*> the phrase of the CALL when its operand is a data item.
*> Five CALL statements. SHWPHSUB is a contained program, so its CALL has no exception and executes no ON EXCEPTION
*> phrase; no program SHWPHNOP exists, so that CALL executes the phrase.
*> 1: after ACCEPT SG the phrase is the ACCEPT's, which is not executed: the item keeps NONE. A compiler that gives the
*>    phrase to the CALL stores INNER, or refuses the END-ACCEPT.
*> 2: the same with DISPLAY SG.
*> 3: after ACCEPT W, a data item, the phrase is the CALL's and is executed: OUTER. A compiler that gives every such
*>    phrase to the inner statement leaves NONE or refuses the program.
*> 4: the CALL has an exception, the ACCEPT is executed, the operator presses the enter key, and the ACCEPT's phrase
*>    is executed: INNER.
*> 5: after END-ACCEPT the next NOT ON EXCEPTION is the CALL's: OUTER.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule and formats: §2014:14.5.2.2 with §2014:14.9.1.1 and §2014:14.9.10.1,
*> §2023:14.5.3.3 with §2023:14.9.1.2 and §2023:14.9.11.2.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWPHRAS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  W PIC X(4) VALUE "ABCD".
01  R1 PIC X(5) VALUE "NONE".
01  R2 PIC X(5) VALUE "NONE".
01  R3 PIC X(5) VALUE "NONE".
01  R4 PIC X(5) VALUE "NONE".
01  R5 PIC X(5) VALUE "NONE".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  SG.
    05  SI LINE 1 COLUMN 1 PIC X(4) USING W.
PROCEDURE DIVISION.
MAIN-PARA.
    CALL "SHWPHSUB" ON EXCEPTION
        ACCEPT SG
            NOT ON EXCEPTION MOVE "INNER" TO R1
        END-ACCEPT
    END-CALL
    CALL "SHWPHSUB" ON EXCEPTION
        DISPLAY SG
            NOT ON EXCEPTION MOVE "INNER" TO R2
        END-DISPLAY
    END-CALL
    CALL "SHWPHSUB" ON EXCEPTION
        ACCEPT W
        NOT ON EXCEPTION MOVE "OUTER" TO R3
    END-CALL
    CALL "SHWPHNOP" ON EXCEPTION
        ACCEPT SI OF SG
            NOT ON EXCEPTION MOVE "INNER" TO R4
        END-ACCEPT
    END-CALL
    CALL "SHWPHSUB" ON EXCEPTION
        ACCEPT SG
            NOT ON EXCEPTION MOVE "INNER" TO R5
        END-ACCEPT
        NOT ON EXCEPTION MOVE "OUTER" TO R5
    END-CALL
    MOVE SPACES TO RESULT-LINE
    STRING "1 SCREEN ACCEPT IN A CALL WITHOUT EXCEPTION " R1 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "2 SCREEN DISPLAY IN A CALL WITHOUT EXCEPTION " R2 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "3 DEVICE ACCEPT IN A CALL WITHOUT EXCEPTION " R3 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "4 SCREEN ACCEPT IN A CALL WITH EXCEPTION " R4 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    MOVE SPACES TO RESULT-LINE
    STRING "5 AFTER END-ACCEPT " R5 DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWPHSUB.
PROCEDURE DIVISION.
SUB-PARA.
    GOBACK.
END PROGRAM SHWPHSUB.
END PROGRAM SHWPHRAS.
