*>--- conformance-case
*> id: scr-sr-signed-method-result-as-a-line-number
*> rules: [2002-SR-14.8.10.2-3, 2014-SR-14.9.10.2-3, SR-14.9.11.3-3]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: scr-sr-signed-method-result-as-a-line-number-control
*> requires: [A.4.2]
*> source-format: free
*>---
*> §2002:14.8.10.2 SR3: "Identifier-2 and identifier-3 shall be unsigned integer data items." A refusal: the identifier
*> of the LINE phrase is an inline method invocation (§2002:8.4.2.1.1, format 4). It references an item with the
*> description of the RETURNING item of the method (§2002:8.4.2.4.3 GR1 b), PIC S9(2), a signed integer. Nothing else in
*> the program is wrong: in the control the method returns PIC 9(2). A compiler that asks only for a number fails.
*> The later texts have the same rule: §2014:14.9.10.2 SR3, §2023:14.9.11.3 SR3.
IDENTIFICATION DIVISION.
CLASS-ID. SRPPLACE.
IDENTIFICATION DIVISION.
FACTORY.
PROCEDURE DIVISION.
IDENTIFICATION DIVISION.
METHOD-ID. THE-LINE.
DATA DIVISION.
LINKAGE SECTION.
01  RES PIC S9(2).
PROCEDURE DIVISION RETURNING RES.
    MOVE 5 TO RES
    GOBACK.
END METHOD THE-LINE.
END FACTORY.
END CLASS SRPPLACE.
IDENTIFICATION DIVISION.
PROGRAM-ID. SRPMTLN.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS SRPPLACE.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  R1 PIC X(4) VALUE "NONE".
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 VALUE " ".
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1
        AT LINE SRPPLACE :: "THE-LINE" *> <<
        NOT ON EXCEPTION MOVE "OK" TO R1
    END-DISPLAY
    DISPLAY RESULT-GAP
    DISPLAY R1
    STOP RUN.
END PROGRAM SRPMTLN.
