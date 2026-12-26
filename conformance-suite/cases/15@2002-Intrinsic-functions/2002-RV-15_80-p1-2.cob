*>--- conformance-case
*> id: 2002-RV-15_80-p1-2
*> rules: [2002-RV-15.80-p1, 2014-RV-15.6-T22.86, 2014-RV-15.92-p1, RV-15.99.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.80 (§2014:15.92, §2023:15.99.1): "The WHEN-COMPILED function returns the date and time the compilation unit was compiled as
*> provided by the system on which the compilation unit was compiled."
*> RT is the time at the start of the run. The program refers to WHEN-COMPILED for the first time only after the second of the
*> run-time clock has changed. Both stamps, brought to Greenwich time, say whether the compilation was after the start of the run:
*> it was not. A compiler that takes the clock at the first reference in the run unit has a later time.
IDENTIFICATION DIVISION.
PROGRAM-ID. WCBEF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 RT.
   05 RT-DATE PIC 9(8).
   05 RT-HOUR PIC 99.
   05 RT-MIN PIC 99.
   05 RT-SEC PIC 99.
   05 RT-HUN PIC 99.
   05 RT-SIGN PIC X.
   05 RT-OFFH PIC 99.
   05 RT-OFFM PIC 99.
01 RT-T PIC S9(15).
01 WC.
   05 WC-DATE PIC 9(8).
   05 WC-HOUR PIC 99.
   05 WC-MIN PIC 99.
   05 WC-SEC PIC 99.
   05 WC-HUN PIC 99.
   05 WC-SIGN PIC X.
   05 WC-OFFH PIC 99.
   05 WC-OFFM PIC 99.
01 WC-T PIC S9(15).
01 NW PIC X(21).
PROCEDURE DIVISION.
MAIN-PARA.
    MOVE FUNCTION CURRENT-DATE TO RT
    MOVE RT TO NW
    PERFORM UNTIL NW (1:14) NOT = RT (1:14)
        MOVE FUNCTION CURRENT-DATE TO NW
    END-PERFORM
    MOVE FUNCTION WHEN-COMPILED TO WC
    COMPUTE RT-T = FUNCTION INTEGER-OF-DATE (RT-DATE) * 8640000
        + RT-HOUR * 360000 + RT-MIN * 6000 + RT-SEC * 100 + RT-HUN
    IF RT-SIGN = "+"
        COMPUTE RT-T = RT-T - RT-OFFH * 360000 - RT-OFFM * 6000
    END-IF
    IF RT-SIGN = "-"
        COMPUTE RT-T = RT-T + RT-OFFH * 360000 + RT-OFFM * 6000
    END-IF
    COMPUTE WC-T = FUNCTION INTEGER-OF-DATE (WC-DATE) * 8640000
        + WC-HOUR * 360000 + WC-MIN * 6000 + WC-SEC * 100 + WC-HUN
    IF WC-SIGN = "+"
        COMPUTE WC-T = WC-T - WC-OFFH * 360000 - WC-OFFM * 6000
    END-IF
    IF WC-SIGN = "-"
        COMPUTE WC-T = WC-T + WC-OFFH * 360000 + WC-OFFM * 6000
    END-IF
    IF WC-T NOT > RT-T
        DISPLAY "COMPILED BEFORE THE RUN"
    ELSE
        DISPLAY "COMPILED AFTER THE START OF THE RUN"
    END-IF
    STOP RUN.
