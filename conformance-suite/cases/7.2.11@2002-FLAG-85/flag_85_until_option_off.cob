*>--- conformance-case
*> id: flag_85_until_option_off
*> rules: [2002-GR-7.2.11.3-2, 2014-GR-7.3.12.3-2]
*> accept: [2002, 2014]
*> flag: {kind: directive, at: [2002, 2014]}
*> control: flag_85_until_option_off_control
*> source-format: free
*>---
*> §2002:7.2.11.3 GR2: "If ON is explicitly or implicitly specified for
*> an option, the warning mechanism is enabled for that option for all
*> text that follows until the end of the compilation group is reached,
*> a FLAG-85 directive is encountered that turns off all flagging
*> options, or a FLAG-85 directive is encountered that turns off that
*> option." DIVIDE is turned off, and the reference to NUMVAL after it
*> is flagged as before.
*> The marked line is flagged and the program gives its result all the
*> same. Fails if the compiler reports no diagnostic at the marked line
*> that it does not report for the control.
IDENTIFICATION DIVISION.
PROGRAM-ID. FL85UO.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 NV PIC 999.
01 NV-E PIC ZZ9.
PROCEDURE DIVISION.
MAIN-P.
    DISPLAY "OFF"
>>FLAG-85 NUMVAL DIVIDE ON
>>FLAG-85 DIVIDE OFF
    COMPUTE NV = FUNCTION NUMVAL ("56") *> <<
    MOVE NV TO NV-E
    DISPLAY NV-E
    STOP RUN.
