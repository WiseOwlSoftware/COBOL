*>--- conformance-case
*> id: current_date_differential_is_that_of_when_compiled
*> rules: [2002-RV-15.16-p1, 2014-RV-15.18-p1, RV-15.21.1-p1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2002:15.16 p1 (§2014:15.18 p1, §2023:15.21.1 p1): the value of
*> CURRENT-DATE represents the "local time differential factor provided by
*> the system on which the function is evaluated".
*> COBOL 2002 has one other element with the differential of the system:
*> WHEN-COMPILED, "as provided by the system on which the compilation unit
*> was compiled" (§2002:15.80 p1). The program is compiled and run on one
*> system, so the two differentials are the same number of minutes from
*> Coordinated Universal Time (§2002:15.16.2 RV1 and §2002:15.80.2 RV1,
*> positions 17 to 21), and a system that has none returns 0 at position 17
*> of both. A difference of one hour or less is let pass, for a change to or
*> from summer time between the compilation and the run.
*> Fails, where the local time is more than an hour from Coordinated
*> Universal Time, if CURRENT-DATE returns a constant differential, one with
*> the other sign, or none.
IDENTIFICATION DIVISION.
PROGRAM-ID. CDIFFWC.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 C PIC X(21).
01 W PIC X(21).
01 V PIC X(5).
01 VP REDEFINES V.
   05 V-SIGN PIC X.
   05 V-HOUR PIC 99.
   05 V-MINUTE PIC 99.
01 M PIC S9(4).
01 C-M PIC S9(4).
01 W-M PIC S9(4).
01 D PIC S9(4).
PROCEDURE DIVISION.
MAIN-P.
    MOVE FUNCTION CURRENT-DATE TO C
    MOVE FUNCTION WHEN-COMPILED TO W
    MOVE C (17:5) TO V
    PERFORM TAKE-MINUTES
    MOVE M TO C-M
    MOVE W (17:5) TO V
    PERFORM TAKE-MINUTES
    MOVE M TO W-M
    COMPUTE D = C-M - W-M
    EVALUATE TRUE
        WHEN C (17:1) = "0" AND W (17:1) = "0"
        WHEN C (17:1) NOT = "0" AND W (17:1) NOT = "0"
                AND D >= -60 AND D <= 60
            DISPLAY "THE DIFFERENTIAL OF THE SYSTEM"
        WHEN OTHER
            DISPLAY "ANOTHER DIFFERENTIAL " C " " W
    END-EVALUATE
    STOP RUN.
TAKE-MINUTES.
    COMPUTE M = V-HOUR * 60 + V-MINUTE
    IF V-SIGN = "-"
        COMPUTE M = 0 - M
    END-IF.
