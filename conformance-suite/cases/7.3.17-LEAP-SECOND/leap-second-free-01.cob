*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_fdt_argument3_time_form
*> rules: [GR-7.3.17.4-1, AR-15.40.3-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:15.40.3 AR4 - "Argument-3 shall be a value in standard numeric
      *> time form." §2023:15.5.5 IS that form: "A value in standard numeric time
      *> form is a numeric value representing seconds past midnight. If the
      *> LEAP-SECOND directive with the OFF phrase is in effect, the value
      *> shall be greater than or equal to zero and less than 86,400."
      *> §2023:7.3.17.4 GR5 says the same, and OFF is the implied default, so this
      *> unit - which specifies no LEAP-SECOND directive - is the OFF case.
      *> The ON case is pinned by pb65_leap_second_on, whose T8 line runs
      *> FORMATTED-DATETIME at 86400 and gets 235960.
      *>
      *> The admissible interval is therefore [0, 86400): 0 and 86399 are
      *> legal VALUES, 86400 is the first illegal one and a negative value is
      *> below the floor. Outside the interval §2023:15.3 AR14 sets
      *> EC-ARGUMENT-FUNCTION, which the declarative observes; the returned
      *> value on those legs is implementor-defined by rule 14's last
      *> sentence and is deliberately not asserted.
      *>
      *> "A VALUE ... representing seconds past midnight" is NOT restricted
      *> to integers: §2023:15.3.3.2 gives the common time formats a fractional
      *> seconds representation, so line 3 carries 18867.812479168304 (the
      *> value Annex D.31.5.4/D.31.5.7 uses) and renders it at the format's
      *> own fraction width.
      *>
      *> Derivations: §2023:15.5.2 makes 143951 = 1995-02-15. 0 seconds past
      *> midnight is 00:00:00 and 86399 is 23:59:59 (86399 = 23*3600 +
      *> 59*60 + 59). 18867.812479168304 is 05:14:27.812479168304 (18867 =
      *> 5*3600 + 14*60 + 27); the format 'hhmmss.ss' has TWO fraction
      *> digits and is BASIC, and §2023:15.3.3.2 says "the decimal separator does
      *> not appear in the data associated with a basic common time format
      *> with fractional seconds representation" - so 05142781, not
      *> 051427.81.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1FDT04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC X(40).
       01 D  PIC 9(7) VALUE 143951.
       01 SF PIC 9(5)V9(12) VALUE 18867.812479168304.
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> "greater than or equal to zero" - zero is IN the form.
           DISPLAY "1-FLOOR-ZERO"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D 0) TO R
           DISPLAY "  " R
      *> The last value below 86,400.
           DISPLAY "2-CEILING-86399"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D 86399)
               TO R
           DISPLAY "  " R
      *> A FRACTIONAL value is a value in standard numeric time form.
           DISPLAY "3-A-FRACTIONAL-VALUE-IS-A-VALUE"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss.ss" D SF)
               TO R
           DISPLAY "  " R
      *> "less than 86,400" - 86400 is the FIRST illegal value under OFF.
           DISPLAY "4-86400-IS-THE-FIRST-ILLEGAL-VALUE"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D 86400)
               TO R
      *> The form has a FLOOR as well as a ceiling.
           DISPLAY "5-BELOW-THE-FLOOR"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D -1) TO R
           GOBACK.
END PROGRAM L1FDT04.
*>--- test
*> id: pb1379_time_form_floor_float_carriers_on
*> rules: [GR-7.3.17.4-4]
*> accept: [2023]
*> portable: unverified
*>---
       >>LEAP-SECOND ON
      *> kb/Work PB1379 (row GR-7.3.17.4-4) - 7.3.17.4 GR4: with LEAP-SECOND ON "a standard numeric time
      *>   form value shall be greater than or equal to zero and less than 86,401".  The floor is the
      *>   same under ON as under OFF: a COMP-2 / COMP-1 argument of -1.0E-10 is below zero and takes the
      *>   out-of-range path (EC-ARGUMENT-FUNCTION, observed by the declarative) instead of being
      *>   truncated to 0 and formatted as midnight.  The ceiling is 86,401 EXCLUSIVE: 86400 (the leap
      *>   second) is in the form and 86401 is the first value out of it.
      *>   Also 15.54.4 r2: LOCALE-TIME-FROM-SECONDS returns "a character-string containing hours,
      *>   minutes, and seconds of the time specified by argument-1" - for the leap second that time is 23:59:60 (15.3.3.3: the
      *>   seconds subfield may be 60 under ON), the same reading FORMATTED-TIME gives 86400 (235960),
      *>   not the 24:00:00 a day does not have.  The locale is NAMED (de-DE, time pattern HH:mm:ss) so the
      *>   expected text does not depend on the host's current locale.
      *>   cite.py --check 7.3.17.4 "a standard numeric time form value shall be greater than or equal
      *>     to zero and less than 86,401" -> OK 7.3.17.4 4)
      *>   cite.py --check 15.54.4 "The returned value is a character-string containing hours,
      *>     minutes, and seconds of the time specified by argument-1" -> OK 15.54.4 2)
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1379FLN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE GER IS "de-DE".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SECS2 COMP-2 VALUE -1.0E-10.
       01 SECS1 COMP-1 VALUE -1.0E-10.
       01 LEAP COMP-2 VALUE 86400.
       01 OVER COMP-2 VALUE 86401.
       01 D    PIC 9(7) VALUE 143951.
       01 R    PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "1-FORMATTED-TIME-COMP-2-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" SECS2) TO R
           DISPLAY "2-FORMATTED-TIME-COMP-1-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" SECS1) TO R
           DISPLAY "3-FORMATTED-DATETIME-COMP-2-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D SECS2)
               TO R
           DISPLAY "4-LOCALE-TIME-FROM-SECONDS-COMP-2-BELOW-ZERO"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(SECS2) TO R
           DISPLAY "5-THE-LEAP-SECOND-IS-IN-THE-FORM"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" LEAP) TO R
           DISPLAY "  " R
           DISPLAY "6-86401-IS-THE-FIRST-VALUE-OUT-OF-IT"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" OVER) TO R
           DISPLAY "7-LOCALE-TIME-OF-THE-LEAP-SECOND"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(86400 GER) TO R
           DISPLAY "  " FUNCTION TRIM(R)
           DISPLAY "8-LOCALE-TIME-OF-THE-LAST-ORDINARY-SECOND"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(86399 GER) TO R
           DISPLAY "  " FUNCTION TRIM(R)
           GOBACK.
END PROGRAM PB1379FLN.
*>--- test
*> id: pb65_leap_second_on
*> rules: [GR-7.3.17.4-4, GR-7.3.17.4-6, AR-15.79.3-4, RV-15.92.4-1, DOC-A.1-112]
*> accept: [2023]
*> portable: unverified
*>---
       >>LEAP-SECOND ON
      *> kb/Work PB65 (AR-15.79.3-4). ISO §2023:7.3.17.4 GR4: with LEAP-SECOND ON
      *> "a standard numeric time form value shall be greater than or equal to
      *> zero and less than 86,401"; §2023:15.3.3.3: the seconds subfield "shall
      *> contain a value that is greater than or equal to 00 and less than 61
      *> when the LEAP-SECOND directive with the ON phrase is in effect". So
      *> "235960" is a valid hhmmss time and §2023:15.79.4 RV1's (H*3600 + M*60 + S)
      *> is 86400; FORMATTED-TIME presents 86400 as 23:59:60; COMBINED-DATETIME
      *> accepts 86400 (§2023:15.17.3 AR2). Before this the directive was consumed
      *> and discarded: SECONDS-FROM-FORMATTED-TIME("hhmmss", "235960") answered
      *> 0 (the EC-ARGUMENT-FUNCTION default) and killed the run unit under
      *> checking. The reported side (a 60 from CURRENT-DATE etc.) is the
      *> implementor's and stays "never" (docs/CONFORMANCE.md A.1 item 111).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65LEAPON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(6)V99.
       01 T  PIC 99.
       01 S  PIC X(15).
       01 C  PIC 9(7)V9(5).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss", "235960").
           DISPLAY "T1 SFFT(235960)=" R.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss", "235959").
           DISPLAY "T2 SFFT(235959)=" R.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME("hhmmss", "235960").
           DISPLAY "T3 TFD(235960)=" T.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME("hhmmss", "235961").
           DISPLAY "T4 TFD(235961)=" T.
           MOVE FUNCTION FORMATTED-TIME("hhmmss", 86400) TO S.
           DISPLAY "T5 FT(86400)=" S.
           MOVE FUNCTION FORMATTED-TIME("hhmmss.ss", 86400.5) TO S.
           DISPLAY "T6 FT(86400.5)=" S.
           COMPUTE C = FUNCTION COMBINED-DATETIME(1, 86400).
           DISPLAY "T7 CD(1 86400)=" C.
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss", 1, 86400) TO S.
           DISPLAY "T8 FDT(1 86400)=" S.
           GOBACK.
END PROGRAM PB65LEAPON.
*>--- test
*> id: pb1379_time_form_floor_float_carriers_off
*> rules: [GR-7.3.17.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1379 (rows GR-7.3.17.4-5, and GR-7.3.17.4-4 in the sibling program) - 7.3.17.4 GR5: with
      *>   LEAP-SECOND OFF (the implied default) "a standard numeric time form value shall be greater
      *>   than or equal to zero and less than 86,400".  The formatted-time family screened the LANDED
      *>   seconds, and the float landing TRUNCATED toward zero first: a COMP-2 / COMP-1 argument of
      *>   -1.0E-10 became 0 and was formatted as midnight with no condition, while the same value in a
      *>   fixed-point item (and COMBINED-DATETIME's own binary64 body) was refused.  15.3 rule: a value
      *>   outside the form is an incorrect argument and sets EC-ARGUMENT-FUNCTION, which the
      *>   declarative observes; the returned value on a CAUGHT leg is the implementor's and is not
      *>   asserted.  Zero is IN the form ("greater than or equal to zero"), as is a fractional value.
      *>   Derivations: 0 seconds = 00:00:00; 3661.5 = 1*3600 + 1*60 + 1.5 = 01:01:01(.5); the format
      *>   "hhmmss" shows whole seconds.
      *>   cite.py --check 7.3.17.4 "a standard numeric time form value shall be greater than or equal
      *>     to zero and less than 86,400" -> OK 7.3.17.4 5)
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1379FLO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SECS2 COMP-2 VALUE -1.0E-10.
       01 SECS1 COMP-1 VALUE -1.0E-10.
       01 NS   PIC S9V9(12) VALUE -0.0000000001.
       01 ZRO  COMP-2 VALUE 0.
       01 FRC  COMP-2 VALUE 3661.5.
       01 D    PIC 9(7) VALUE 143951.
       01 R    PIC X(40).
       01 N    PIC 9(7)V9(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "1-FORMATTED-TIME-COMP-2-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" SECS2) TO R
           DISPLAY "2-FORMATTED-TIME-COMP-1-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" SECS1) TO R
           DISPLAY "3-FORMATTED-TIME-FIXED-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" NS) TO R
           DISPLAY "4-FORMATTED-DATETIME-COMP-2-BELOW-ZERO"
           MOVE FUNCTION FORMATTED-DATETIME("YYYYMMDDThhmmss" D SECS2)
               TO R
           DISPLAY "5-LOCALE-TIME-FROM-SECONDS-COMP-2-BELOW-ZERO"
           MOVE FUNCTION LOCALE-TIME-FROM-SECONDS(SECS2) TO R
           DISPLAY "6-COMBINED-DATETIME-COMP-2-BELOW-ZERO"
           COMPUTE N = FUNCTION COMBINED-DATETIME(1 SECS2)
           DISPLAY "7-ZERO-IS-IN-THE-FORM"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" ZRO) TO R
           DISPLAY "  " R
           DISPLAY "8-A-FRACTIONAL-FLOAT-IS-IN-THE-FORM"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" FRC) TO R
           DISPLAY "  " R
           GOBACK.
END PROGRAM PB1379FLO.
*>--- test
*> id: pb1379_time_form_floor_sdidi_carrier
*> rules: [GR-7.3.17.4-5]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB1379 - the SDIDI carrier of the floor.  Under ARITHMETIC IS STANDARD-DECIMAL a seconds
      *>   argument written as an arithmetic expression is an SDIDI intermediate, landed at 18 fraction
      *>   digits (15.3.3.2).  7.3.17.4 GR5 (LEAP-SECOND OFF, implied): "a standard numeric time form
      *>   value shall be greater than or equal to zero and less than 86,400".  The landing truncated
      *>   toward zero, so Z - 1.0E-30 (below zero by far less than a unit of the 18th digit) became 0
      *>   and was formatted as midnight; it now lands negative and takes the out-of-range path
      *>   (EC-ARGUMENT-FUNCTION, observed by the declarative; the returned value on a CAUGHT leg is the
      *>   implementor's and is not asserted).  Z is zero, so Z + 3661.5 is 01:01:01.5 and Z + 86399 is
      *>   23:59:59, both in the form (3661 = 1*3600 + 1*60 + 1; 86399 = 23*3600 + 59*60 + 59).
      *>   cite.py --check 7.3.17.4 "a standard numeric time form value shall be greater than or equal
      *>     to zero and less than 86,400" -> OK 7.3.17.4 5)
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1379SDI.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z  PIC 9 VALUE 0.
       01 R  PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  CAUGHT".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "1-BELOW-ZERO-BY-A-TINY-AMOUNT"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" Z - 1.0E-30) TO R
           DISPLAY "2-FRACTIONAL-VALUE-IN-THE-FORM"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" Z + 3661.5) TO R
           DISPLAY "  " R
           DISPLAY "3-LAST-SECOND-OF-THE-DAY"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" Z + 86399) TO R
           DISPLAY "  " R
           DISPLAY "4-86400-IS-OUT-UNDER-OFF"
           MOVE FUNCTION FORMATTED-TIME("hhmmss" Z + 86400) TO R
           GOBACK.
END PROGRAM PB1379SDI.
*>--- test
*> id: pb65_leap_second_off
*> rules: [GR-7.3.17.4-5, GR-7.3.17.4-7, AR-15.79.3-4, RV-15.92.4-1, DOC-A.1-112]
*> accept: [2023]
*> portable: unverified
*>---
       >>LEAP-SECOND OFF
      *> kb/Work PB65 — the OFF twin of pb65_leap_second_on (§2023:7.3.17.4 GR1: OFF
      *> is the implied default; GR5: standard numeric time form is [0, 86,400);
      *> §2023:15.3.3.3's seconds subfield is 00..59). "235960" is invalid — an
      *> EC-ARGUMENT-FUNCTION and the §2023:15.3 default returned value (0 / spaces),
      *> and TEST-FORMATTED-DATETIME reports position 5 (the first character at
      *> which the error can be determined — a '6' in the tens of seconds).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65LEAPOFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(6)V99.
       01 T  PIC 99.
       01 S  PIC X(15).
       01 C  PIC 9(7)V9(5).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss", "235960").
           DISPLAY "T1 SFFT(235960)=" R.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss", "235959").
           DISPLAY "T2 SFFT(235959)=" R.
           COMPUTE T = FUNCTION TEST-FORMATTED-DATETIME("hhmmss", "235960").
           DISPLAY "T3 TFD(235960)=" T.
           MOVE FUNCTION FORMATTED-TIME("hhmmss", 86400) TO S.
           DISPLAY "T5 FT(86400)=[" S "]".
           MOVE FUNCTION FORMATTED-TIME("hhmmss", 86399) TO S.
           DISPLAY "T6 FT(86399)=[" S "]".
           COMPUTE C = FUNCTION COMBINED-DATETIME(1, 86400).
           DISPLAY "T7 CD(1 86400)=" C.
           GOBACK.
END PROGRAM PB65LEAPOFF.
*>--- test
*> id: pb1378_leap_second_between_units
*> rules: [SR-7.3.17.3-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 7.3.17.3 SR1 (cite.py --check 7.3.17.3 "The LEAP-SECOND directive shall not be specified within a compilation
      *> unit." -> OK 1)): the directive below is written BETWEEN two sibling compilation units - after END PROGRAM PB1378A and before
      *> PB1378B's IDENTIFICATION DIVISION - which is outside both, so it is legal. 7.3.4 GR5 (cite.py --check 7.3.4 "A compiler directive
      *> applies to all of the source text and library text that follows" -> OK 5)): it governs the text that FOLLOWS, so unit A runs under
      *> the implied OFF (7.3.17.4 GR1) and unit B under ON. 15.79.4: SECONDS-FROM-FORMATTED-TIME("hhmmss", "235960") is 86400 (8640000 in
      *> PIC 9(6)V99) only where the seconds subfield 60 is admissible (15.3.3.3, "less than 61 ... when the LEAP-SECOND directive with the
      *> ON phrase is in effect"); under OFF "235960" is invalid and the default returned value is 0. kb/Work PB1378.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1378A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(6)V99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME
               ("hhmmss", "235960").
           DISPLAY "A SFFT(235960)=" R.
           CALL "PB1378B".
           GOBACK.
       END PROGRAM PB1378A.
       >>LEAP-SECOND ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1378B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R  PIC 9(6)V99.
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME
               ("hhmmss", "235960").
           DISPLAY "B SFFT(235960)=" R.
           GOBACK.
       END PROGRAM PB1378B.
*>--- test
*> id: pb65-leap-second-within-unit
*> rules: [SR-7.3.17.3-1, AR-15.79.3-4]
*> portable: unverified
*>---
      *> ISO 7.3.17.3 SR1: "The LEAP-SECOND directive shall not be specified within a compilation unit." A
      *> >>LEAP-SECOND after the first IDENTIFICATION DIVISION is inside the unit - COBOL2652 (kb/Work PB65; the
      *> placement rule is data on the directive's row, judged by DirectivePlacementPass since kb/Work PB1378 -
      *> it was COBOL1650 from the LEAP-SECOND stage's own latch).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB65NLEAPIN.
       >>LEAP-SECOND ON
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(6).
       PROCEDURE DIVISION.
           COMPUTE R = FUNCTION SECONDS-FROM-FORMATTED-TIME("hhmmss", "235960").
           STOP RUN.
*>--- test
*> id: pb1377-push-leap-second-within-unit
*> rules: [SR-7.3.17.3-1, SR-7.3.22.3-2]
*> portable: unverified
*>---
*> ISO/IEC 1989:2023 7.3.22.3 SR2 (cite.py --check 7.3.22.3 "If directive-name is specified, the PUSH directive shall not be
*> specified where directive-name must not be specified." -> OK 2)) with 7.3.17.3 SR1: LEAP-SECOND must not be specified within a
*> compilation unit, so a PUSH naming it there is the same violation. kb/Work PB1377. Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1377N01.
       PROCEDURE DIVISION.
       >>PUSH LEAP-SECOND
           DISPLAY "A".
           STOP RUN.
