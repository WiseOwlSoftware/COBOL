*>--- conformance-case
*> id: scr-fmt-erase
*> rules: [2002-FMT-13.16.19.1, 2014-FMT-13.18.21.1, FMT-13.18.21.2]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> stdin: scr-fmt-erase.in
*> source-format: free
*> portable: unverified
*>---
*> §2002:13.16.19.1, the general format of the ERASE clause: END OF LINE, END OF SCREEN, EOL or EOS, where END
*> and OF are optional words (§2002:5.2.3: they are not underlined, so each may be left out). Six items write the
*> four alternatives in full, then OF LINE without END and END SCREEN without OF. The screen is displayed, which
*> is when the clause acts, and then accepted: each item is one position that holds a space, its AUTO clause moves
*> the cursor to the next item (§2002:13.16.3.2 GR4), and the keys ABCDE fill the first five before the enter key.
*> A compiler that lacks a form does not translate the program, and one that drops an entry with the clause leaves
*> a gap in the result line.
*> The later texts have the same format: §2014:13.18.21.1, §2023:13.18.21.2.
*> The standard input holds the keys of the operator; a line end is the enter key.
IDENTIFICATION DIVISION.
PROGRAM-ID. SFMERA.
DATA DIVISION.
WORKING-STORAGE SECTION.
01  WS-KEYED.
    05  WS-1 PIC X VALUE SPACE.
    05  WS-2 PIC X VALUE SPACE.
    05  WS-3 PIC X VALUE SPACE.
    05  WS-4 PIC X VALUE SPACE.
    05  WS-5 PIC X VALUE SPACE.
    05  WS-6 PIC X VALUE SPACE.
01  RESULT-LINE PIC X(60).
01  RESULT-GAP PIC X(60) VALUE ALL "*".
SCREEN SECTION.
01  S1 AUTO.
    05  LINE 1 COLUMN 1 ERASE END OF LINE PIC X USING WS-1.
    05  LINE 2 COLUMN 1 ERASE END OF SCREEN PIC X USING WS-2.
    05  LINE 3 COLUMN 1 ERASE EOL PIC X USING WS-3.
    05  LINE 4 COLUMN 1 ERASE EOS PIC X USING WS-4.
    05  LINE 5 COLUMN 1 ERASE OF LINE PIC X USING WS-5.
    05  LINE 6 COLUMN 1 ERASE END SCREEN PIC X USING WS-6.
PROCEDURE DIVISION.
MAIN-PARA.
    DISPLAY S1 END-DISPLAY
    ACCEPT S1 END-ACCEPT
    MOVE SPACES TO RESULT-LINE
    STRING "KEYED=" WS-KEYED "." DELIMITED BY SIZE
        INTO RESULT-LINE
    DISPLAY RESULT-GAP
    DISPLAY RESULT-LINE
    STOP RUN.
