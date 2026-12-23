      *>--- conformance-case
      *> id: pb6712-switch-mnemonic-as-condition
      *> rules: [1985-SR-VI.6.3.1.4-p1, SR-8.8.4.6.1-p1,
      *>    2014-SR-8.4.3.2-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6712. §1985:VI.6.3.1.4: the switch-status condition is written
      *> condition-name-1, the name SPECIAL-NAMES associates with the switch's ON or
      *> OFF status; the switch's mnemonic-name SW1 is no condition. Refused at every
      *> edition (§2023:8.8.4.6.2 writes the same format). The test: the diagnostic
      *> at --std 85 cites the 1985 rule and no 2023 clause, which
      *> EditionCitationNetDriftTests asks of this id.
      *>   cite.py --check §1985:VI.6.3.1.4 "The result of the test is true if the
      *>     switch is set to the specified position corresponding to condition-name-1"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6712SW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF SW1
               DISPLAY "X"
           END-IF.
           STOP RUN.
