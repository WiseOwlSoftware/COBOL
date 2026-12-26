      *>--- conformance-case
      *> id: 2002-SR-12_2_5_2-4
      *> rules: [2002-SR-12.2.5.2-4, 2014-SR-12.3.5.2-4,
      *>    SR-12.3.6.3-4, 2014-FMT-12.3.5.1, 2002-FMT-12.2.5.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:12.2.5.2 SR4 (§2014:12.3.5.2 SR4, §2023:12.3.6.3 SR4):
      *> with neither a computer-name nor a clause in the
      *> OBJECT-COMPUTER paragraph, its second period "may be omitted".
      *> OCPER omits it
      *> and OCPER2 writes it. OCPER3 has a computer-name and OCPER4 a
      *> clause, each with the period that is required there: this
      *> program is the control of 2014-SR-12_3_5_2-4 and
      *> 2014-SR-12_3_5_2-4-2, which leave that period out. Under REV, B
      *> is before A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCPER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-MSG PIC X(12) VALUE "OBJ-COMP OK".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-MSG
           CALL "OCPER2"
           CALL "OCPER3"
           CALL "OCPER4"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM OCPER.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCPER2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. .
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "BOTH PERIODS OK"
           GOBACK.
       END PROGRAM OCPER2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCPER3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET A IS "B" "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NAME AND PERIOD OK"
           GOBACK.
       END PROGRAM OCPER3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCPER4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF X > "B" DISPLAY "CLAUSE AND PERIOD OK"
           ELSE DISPLAY "CLAUSE WITHOUT EFFECT" END-IF
           GOBACK.
       END PROGRAM OCPER4.
