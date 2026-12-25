      *>--- conformance-case
      *> id: suite14_mnemonic_name_without_is_after_an_alphabet
      *> rules: [FMT-12.3.7.2, 2014-FMT-12.3.6.1]
      *> accept: {from: 2014}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.2 (§2014:12.3.6.1 the same): the switch, feature
      *> and device entries follow the ALPHABET clause, and IS is an
      *> optional word of them. The name that opens such an entry is no
      *> further operand of the alphabet's literal-phrase, nor the
      *> locale-name of its LOCALE phrase, which may be left out.
      *> The status R7BMN3 finds is not shown: the scope of a switch is
      *> the implementor's (§2023:12.3.7.4 GR4).
      *> Fails if an entry is taken into the ALPHABET clause, so that
      *> its mnemonic-name or condition-name is unknown.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BMN1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A1 "ZYX"
           SUITE-DISPLAY-DEVICE OUT1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DEVICE" UPON OUT1
           CALL "R7BMN2"
           CALL "R7BMN3"
           STOP RUN.
       END PROGRAM R7BMN1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BMN2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A2 LOCALE
           SUITE-SWITCH SW2 ON S2-ON OFF S2-OFF.
       PROCEDURE DIVISION.
       MAIN-P.
           SET SW2 TO ON
           IF S2-ON DISPLAY "SWITCH ON" END-IF
           SET SW2 TO OFF
           IF S2-OFF DISPLAY "SWITCH OFF" END-IF
           GOBACK.
       END PROGRAM R7BMN2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7BMN3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A3 "A" THRU "C"
           SUITE-SWITCH ON S3-ON.
       PROCEDURE DIVISION.
       MAIN-P.
           IF S3-ON OR NOT S3-ON
               DISPLAY "CONDITION-NAME KNOWN" END-IF
           GOBACK.
       END PROGRAM R7BMN3.
