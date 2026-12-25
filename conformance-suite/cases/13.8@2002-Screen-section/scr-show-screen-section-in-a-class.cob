*>--- conformance-case
*> id: scr-show-screen-section-in-a-class
*> rules: [2002-SR-13.8.2-1, 2014-SR-13.9.2-1, SR-13.9.3-1]
*> accept: {from: 2002}
*> requires: [A.4.2, A.4.10]
*> stdin: scr-show-screen-section-in-a-class.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.8.2 SR1: "Within a class definition, the screen section may be specified only in a factory definition or an
*> instance definition, but not in a method definition." The legal side: the class SHWCSCR has a screen section in its
*> factory definition and one in its instance definition. A factory method accepts the record of the first and a method
*> of an object the record of the second; each shows what the operator keyed. The keys ABC and XYZ go to items that
*> hold spaces, each followed by the enter key. A compiler that allows the section in programs and functions alone does
*> not translate the class.
*> The standard input holds the keys of the operator; a line end is the enter key.
*> The later texts have the same rule: §2014:13.9.2 SR1, §2023:13.9.3 SR1.
IDENTIFICATION DIVISION.
CLASS-ID. SHWCSCR INHERITS BASE.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS BASE.
IDENTIFICATION DIVISION.
FACTORY.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-T PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-T.
PROCEDURE DIVISION.
METHOD-ID. ASKF.
PROCEDURE DIVISION.
ASK-PARA.
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "FACTORY DEFINITION=" WS-T "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE.
END METHOD ASKF.
END FACTORY.
IDENTIFICATION DIVISION.
OBJECT.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-U PIC X(3) VALUE "???".
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S2.
    05  LINE 1 COLUMN 1 PIC X(3) TO WS-U.
PROCEDURE DIVISION.
METHOD-ID. ASKO.
PROCEDURE DIVISION.
ASK-PARA.
    ACCEPT S2 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "INSTANCE DEFINITION=" WS-U "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE.
END METHOD ASKO.
END OBJECT.
END CLASS SHWCSCR.
IDENTIFICATION DIVISION.
PROGRAM-ID. SHWCSCRM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
REPOSITORY.
    CLASS SHWCSCR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  O1 USAGE OBJECT REFERENCE SHWCSCR.
PROCEDURE DIVISION.
MAIN-PARA.
    INVOKE SHWCSCR "ASKF"
    INVOKE SHWCSCR "NEW" RETURNING O1
    INVOKE O1 "ASKO"
    STOP RUN.
END PROGRAM SHWCSCRM.
