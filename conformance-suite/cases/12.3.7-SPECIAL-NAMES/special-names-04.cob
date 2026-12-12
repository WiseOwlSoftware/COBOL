      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1090_empty_special_names_two_periods
      *> rules: [SR-12.3.7.3-31]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> PB1090 - ISO 12.3.7.2 prints "SPECIAL-NAMES. [clauses] ." and
      *>   12.3.7.3 SR31 lets ONE of the two separator periods go when no
      *>   clause is specified, so BOTH spellings of an empty paragraph
      *>   conform: "SPECIAL-NAMES." and "SPECIAL-NAMES. ." (SOURCE-
      *>   COMPUTER and OBJECT-COMPUTER already accepted theirs).
      *> cite.py --check 12.3.7.3 "One of the separator periods may be
      *>   omitted if none of the clauses in the SPECIAL-NAMES paragraph
      *>   is specified" -> OK  12.3.7.3 31)
      *> Derivation: the program compiles and displays its one line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1090.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES. .
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "EMPTY-SPECIAL-NAMES-OK"
           GOBACK.
       END PROGRAM PB1090.
      *>--- test
      *> id: pb862_implementor_names
      *> rules: [SR-12.3.7.3-5, SR-12.3.7.3-8, GR-12.3.7.4-2, GR-12.3.7.4-3, DOC-A.1-189, DOC-A.1-191]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
      *> kb/Work PB862 + PB716 - what a SPECIAL-NAMES switch-name / feature-name / device-name entry may
      *> consist of (ISO 12.3.7.2, rendered from the printed page, PDF p320 / folio 290), at COBOL-85 where the
      *> entry was introduced.  12.3.7.3 SR8: "The implementor shall specify the names that are available for
      *> switch-name-1, feature-name-1, and device-name-1."  WiseOwl COBOL's names are ONE table
      *> (Binding/ImplementorNames.cs; docs/CONFORMANCE.md section 7, A.1 items 189/190/191), and every entry
      *> below names a row of it in the arm its type allows:
      *>   SWITCH-3 - a switch-name with its mnemonic AND both status phrases, written OFF-first.  The status
      *>              groups sit inside CHOICE INDICATORS (5.2.6.4 - any order, each at most once); the old
      *>              grammar spelled them ON-then-OFF only and refused this line with COBOL0001.
      *>   UPSI-7   - a switch-name with a status phrase and no mnemonic (the braced second alternative).
      *>   SYSOUT / CONSOLE - device-names, used by DISPLAY UPON (12.3.7.3 SR7).
      *>   CSP / C01 - feature-names; declared and not used here (their WRITE ADVANCING rules are pinned by
      *>              FileIoDifferentialTests), because a declaration must be ACCEPTED for every row.
      *> Expected values, from the rules: the switches' initial status comes from the external facility
      *> (12.3.7.4 GR4 - WiseOwl COBOL's is the COBOL_<SWITCH-NAME> environment variable, absent = OFF), so SW3-OFF
      *> and U7-OFF hold at entry; SET SW3 TO ON makes SW3-ON true (14.9.39.4 GR5); the CLASS test is the
      *> control that the paragraph still binds its other clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB862NAMES.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-3 IS SW3 OFF STATUS IS SW3-OFF ON STATUS IS SW3-ON
           UPSI-7 ON STATUS IS U7-ON
           SYSOUT IS OUT-DEV
           CONSOLE IS CON-DEV
           CSP IS NO-SPACE
           C01 IS TOP-PAGE
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X VALUE "C".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SW3-OFF DISPLAY "SW3=OFF" UPON OUT-DEV.
           SET SW3 TO ON.
           IF SW3-ON DISPLAY "SW3=ON" UPON CON-DEV.
           IF U7-ON DISPLAY "U7=ON" ELSE DISPLAY "U7=OFF".
           IF D IS HEXDIG DISPLAY "HEX=YES" ELSE DISPLAY "HEX=NO".
           EXIT PROGRAM.
       END PROGRAM PB862NAMES.
      *>--- test
      *> id: pb862-write-advancing-device-mnemonic
      *> rules: [SR-12.3.7.3-7, SR-14.9.51.3-16, 2002-SR-14.8.47.2-16, DOC-A.1-190, DOC-A.1-221]
      *> portable: unverified
      *>---
      *> kb/Work PB862 - ISO 14.9.51.3 SR16: "When mnemonic-name-1 is specified, the name is associated with a
      *> feature-name specified by the implementor."  SYSOUT is a DEVICE-name (docs/CONFORMANCE.md section 7,
      *> A.1 item 189), and 12.3.7.3 SR7 confines a device's mnemonic-name-3 to ACCEPT and DISPLAY.  The WRITE
      *> binder used to treat ANY SPECIAL-NAMES mnemonic as a zero-line advance, whatever it named; the
      *> feature-names are C01 and CSP (A.1 item 190).  COBOL2243.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB862WADV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS OUT-DEV.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT P-OUT ASSIGN TO "PB862WADVF".
       DATA DIVISION.
       FILE SECTION.
       FD P-OUT.
       01 P-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT P-OUT.
           MOVE "AAAA" TO P-REC.
           WRITE P-REC AFTER ADVANCING OUT-DEV.
           CLOSE P-OUT.
           STOP RUN.
      *>--- test
      *> id: pb2500_locale_constant_name
      *> rules: [SR-13.10.3-2, GR-13.10.4-1, SR-12.3.7.3-10, GR-12.3.7.4-5, SR-8.3.2.1-4, DOC-A.1-181]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB2500 lead B - a word that is BOTH a declared
      *> constant-name and an implementor system-name, written where the
      *> LOCALE clause admits either ({external-locale-name-1 |
      *> literal-4}), names the CONSTANT'S locale.
      *>   cite.py --check 13.10.3 "constant-name-1 may be used anywhere
      *>     that a format specifies a literal" -> OK 13.10.3 2)
      *>   cite.py --check 13.10.4 "as if literal-1" -> OK 13.10.4 1)
      *>   cite.py --check 8.3.2.1 "A given word may be used as a
      *>     system-name and as a user-defined word" -> OK 8.3.2.1 4)
      *>   cite.py --check 12.3.7.4 "external-locale-name-1"
      *>     -> OK 12.3.7.4 5) (the implementor specifies the allowable
      *>     external-locale-names and literal-4 values)
      *>   cite.py --check 12.3.7.3 "Literal-4 and literal-9 shall be
      *>     alphanumeric or national literals" -> OK 12.3.7.3 10)
      *> The standard does not say which reading such a word gets; the
      *> implementor's determination (docs/CONFORMANCE.md DOC-A.1-181,
      *> the same one DOC-A.1-71 makes for ASSIGN) is that the program's
      *> own declaration of the word wins.
      *> Each leg can fail:
      *>   LK - FR_FR is a constant standing for "ja-JP", so the date is
      *>     the ja-JP form 2026/08/19; read as the system-name fr_FR it
      *>     would be the fr-FR form of leg LF.
      *>   LF - the literal "fr-FR": 19/08/2026, the answer leg LK would
      *>     give if the constant were never consulted.
      *>   LW - ja_JP names no constant, so it is the system-name
      *>     external-locale-name-1: the ja-JP form 2026/08/19 (the
      *>     root form 08/19/2026 if the word were ignored).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2500LC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LK IS FR_FR
           LOCALE LF IS "fr-FR"
           LOCALE LW IS ja_JP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  FR_FR CONSTANT AS "ja-JP".
       01  W-D   PIC X(8) VALUE "20260819".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "LK=[" FUNCTION LOCALE-DATE(W-D LK) "]".
           DISPLAY "LF=[" FUNCTION LOCALE-DATE(W-D LF) "]".
           DISPLAY "LW=[" FUNCTION LOCALE-DATE(W-D LW) "]".
           GOBACK.
       END PROGRAM PB2500LC.
