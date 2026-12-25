      *>--- conformance-case
      *> id: 2002-SR-A_2_6_2-5-legal
      *> rules: [2002-SR-A.2.6.2-5, 2002-SR-12.2.6.2-6,
      *>    1985-SR-XIV.3.6.3-4, 2002-FMT-A.2.6.1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.2 SR5: "When mnemonic-name-1 is specified, the
      *> name is associated with a feature-name specified by the
      *> implementor. Mnemonic-name-1 is defined in the SPECIAL-NAMES
      *> paragraph in the environment division." §2002:12.2.6.2 SR6
      *> names SEND and WRITE as the statements that may hold it, and
      *> lets the implementor restrict a feature-name to one of them;
      *> the harness gives one that SEND accepts.
      *> §1985:XIV.3.6.3 SR4 says the same of 1985.
      *> The SEND statements, one with AFTER and one with BEFORE, are
      *> accepted. They are not executed, because which destinations
      *> the message control system knows is no part of the program;
      *> the program shows that it was translated and goes on past
      *> them. The refusal is 2002-SR-A_2_6_2-5.
      *> Fails if SEND refuses the mnemonic-name of the feature, as it
      *> does that of a device.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDMN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SEND-FEATURE IS TOP-LINE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG     PIC X(5) VALUE "HELLO".
       01 WS-SEND PIC X VALUE "N".
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LEN
           STATUS KEY IS OUT-STAT
           DESTINATION TABLE OCCURS 1 TIMES
           ERROR KEY IS OUT-ERR
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-SEND = "Y"
               SEND OUT-CD FROM MSG WITH EMI
                   AFTER ADVANCING TOP-LINE
               SEND OUT-CD FROM MSG WITH EMI
                   BEFORE ADVANCING TOP-LINE
           ELSE
               DISPLAY "SEND TRANSLATED"
           END-IF
           STOP RUN.
