*>--- conformance-case
*> id: 2002-GR-7_2_11_3-2-follows
*> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_until_all_off_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR2: "If ON is explicitly or implicitly specified for
*> an option, the warning mechanism is enabled for that option for all
*> text that follows until the end of the compilation group is reached,
*> a FLAG-85 directive is encountered that turns off all flagging
*> options, or a FLAG-85 directive is encountered that turns off that
*> option." The directives stand in the first program of the group, the
*> flagged statement in the second: the text that follows does not end
*> with the program. A directive that turned another option off lies
*> between them.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F852.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "FIRST"
>>FLAG-85 NUMVAL
>>FLAG-85 DIVIDE OFF
    CALL "W6F8522"
    STOP RUN.
END PROGRAM W6F852.
IDENTIFICATION DIVISION.
PROGRAM-ID. W6F8522.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    COMPUTE NV = FUNCTION NUMVAL ("12") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    GOBACK.
END PROGRAM W6F8522.
