      *>--- conformance-case
      *> id: 2002-GR-14_5_2_1_2_1-p4-2
      *> rules: [2002-GR-14.5.2.1.2.1-p4]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.2.1.2.1 p4: the program collating sequence is
      *> determined before data is placed in the initial state, so
      *> VALUE LOW-VALUE takes the sequence's lowest character
      *> (§2002:12.2.6.3 GR9), here "Z", in the main program and in a
      *> separately compiled initial program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSINIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ZFIRST.
       SPECIAL-NAMES.
           ALPHABET ZFIRST IS "Z" "Q".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-LOW PIC X VALUE LOW-VALUE.
       PROCEDURE DIVISION.
           DISPLAY "MAIN[" W-LOW "]"
           CALL "CSSUB"
           STOP RUN.
       END PROGRAM CSINIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CSSUB IS INITIAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS QFIRST.
       SPECIAL-NAMES.
           ALPHABET QFIRST IS "Q" "Z".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S-LOW PIC X VALUE LOW-VALUE.
       PROCEDURE DIVISION.
           DISPLAY "SUB[" S-LOW "]"
           EXIT PROGRAM.
       END PROGRAM CSSUB.
