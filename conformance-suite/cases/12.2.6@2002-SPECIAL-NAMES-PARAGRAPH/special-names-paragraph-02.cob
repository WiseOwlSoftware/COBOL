      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2spn01_device_mnemonic_accept_display
      *> rules: [2002-SR-12.2.6.2-7]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR7 - "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." The rule GRANTS the two
      *> statements; this case writes both with a mnemonic-name-3
      *> (device-name-1 IS mnemonic-name-3, §2002:12.2.6.1) and shows
      *> them accepted and executed. The refusals beside it are
      *> g2spn02 (SEND ADVANCING) and g2spn03 (SET).
      *>   cite.py --check "§2002:12.2.6.2 SR7" "Mnemonic-name-3 may be
      *>   specified only in the ACCEPT and DISPLAY statements" -> OK
      *> OUT-DEV names the device SYSOUT and IN-DEV the device SYSIN
      *> (implementor device names, §2002:12.2.6.2 SR8). The harness
      *> runs with stdin closed, so what the ACCEPT stores is the
      *> implementor's end-of-input behavior and is not pinned; the
      *> case pins that the ACCEPT FROM IN-DEV compiles and executes
      *> and control passes on.
      *> Derived output:
      *>   DISPLAY-UPON-DEVICE   (DISPLAY ... UPON OUT-DEV)
      *>   ACCEPT-DONE           (after ACCEPT ... FROM IN-DEV)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN04.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS OUT-DEV
           SYSIN IS IN-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W               PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "DISPLAY-UPON-DEVICE" UPON OUT-DEV
           ACCEPT W FROM IN-DEV
           DISPLAY "ACCEPT-DONE"
           GOBACK.
       END PROGRAM G2SPN04.
      *>--- test
      *> id: g2spn02_send_advancing_device_mnemonic
      *> rules: [2002-SR-12.2.6.2-7]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR7 - "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." At 2002 the SEND statement
      *> (§2002:A.2.6.1 Format 2) takes ADVANCING mnemonic-name-1, and
      *> §2002:A.2.6.2 SR5 requires that name to be associated with a
      *> feature-name; OUT-DEV is a mnemonic-name-3 (SYSOUT IS OUT-DEV,
      *> a device-name), so SEND ... BEFORE ADVANCING OUT-DEV (line 39)
      *> breaks SR7 and is refused there.
      *>   cite.py --check "§2002:12.2.6.2 SR7" "Mnemonic-name-3 may be
      *>   specified only in the ACCEPT and DISPLAY statements" -> OK
      *>   cite.py --check "§2002:A.2.6.2 SR5" "When mnemonic-name-1 is
      *>   specified, the name is associated with a feature-name
      *>   specified by the implementor" -> OK
      *> The same program with BEFORE ADVANCING 2 LINES compiles at
      *> --std 2002 with only the COBOL0903 obsolete warnings, so the
      *> one error is the device mnemonic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS OUT-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG             PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           STATUS KEY IS OUT-ST
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEND OUT-CD FROM MSG WITH EMI
               BEFORE ADVANCING OUT-DEV.
           STOP RUN.
      *>--- test
      *> id: g2spn03_set_device_mnemonic
      *> rules: [2002-SR-12.2.6.2-7]
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR7 - "Mnemonic-name-3 may be specified only in
      *> the ACCEPT and DISPLAY statements." OUT-DEV is a
      *> mnemonic-name-3 (SYSOUT IS OUT-DEV), so SET OUT-DEV TO ON
      *> (line 25) breaks SR7 (the SET statement's mnemonic-name is a
      *> switch's mnemonic-name-1, §2002:12.2.6.2 SR5) and is refused
      *> there. The WRITE ADVANCING arm is
      *> cases/12.3.7-SPECIAL-NAMES/pb862-write-advancing-device-
      *> mnemonic, which refuses at 2002.
      *>   cite.py --check "§2002:12.2.6.2 SR7" "Mnemonic-name-3 may be
      *>   specified only in the ACCEPT and DISPLAY statements" -> OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2SPN03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS OUT-DEV.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET OUT-DEV TO ON.
           STOP RUN.
