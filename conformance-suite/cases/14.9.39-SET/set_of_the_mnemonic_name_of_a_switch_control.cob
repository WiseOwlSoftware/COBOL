*>--- conformance-case
*> id: set_of_the_mnemonic_name_of_a_switch_control
*> rules: [SR-14.9.39.3-5, 2014-SR-14.9.35.2-5, 2002-SR-14.8.35.2-5]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:14.9.39.3 SR5, §2014:14.9.35.2 SR5 and §2002:14.8.35.2 SR5:
*> "Mnemonic-name-1 shall be associated with an external switch, the status of
*> which may be altered." The control of set-of-the-mnemonic-name-of-a-device.
IDENTIFICATION DIVISION.
PROGRAM-ID. SETMNEM.
ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    SUITE-DISPLAY-DEVICE IS DEV
    SUITE-SWITCH IS SW ON STATUS IS SW-ON.
PROCEDURE DIVISION.
MAIN-P.
    SET SW TO ON
    IF SW-ON DISPLAY "ON" UPON DEV ELSE DISPLAY "OFF" UPON DEV END-IF
    STOP RUN.
