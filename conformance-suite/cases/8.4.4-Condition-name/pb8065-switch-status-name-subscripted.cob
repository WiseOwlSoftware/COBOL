*>--- conformance-case
*> id: pb8065-switch-status-name-subscripted
*> rules: [FMT-8.4.4.2, 2002-FMT-8.4.3.1]
*> source-format: free
*> portable: unverified
*>---
*> Format 1 of a condition-name, the switch-status condition-name, is the name alone: a qualifier and a
*> subscript belong to Format 2, the condition-name of a conditional variable (§2023:8.4.4.2, §2014:8.4.3.1,
*> §2002:8.4.3.1; the switch-status condition of §1985:VI.6.3.1.4). S-ON (1) is refused and the message says
*> that S-ON is a switch-status condition-name, where it said that S-ON was not declared (kb/Work PB8065).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB8065A.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    UPSI-0 IS SW0 ON STATUS IS S-ON OFF STATUS IS S-OFF.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G PIC X VALUE "g".
PROCEDURE DIVISION.
MP.
    IF S-ON (1) DISPLAY "on" END-IF
    STOP RUN.
